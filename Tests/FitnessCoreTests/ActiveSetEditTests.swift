import XCTest
@testable import FitnessCore

final class ActiveSetEditTests: XCTestCase {
    func testZeroRepCorrectionRevokesEvidenceAcrossReloadAndFinish() throws {
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        let plan = ["Seated row", "Leg press", "Lat pulldown", "Leg curl", "Leg extension", "Dumbbell bench press"].map { Exercise(name: $0) }
        var state = FitnessState(); state.startWorkout(exercises: plan, now: now.addingTimeInterval(-60))
        let a = plan[0]; let id = a.sets[0].id
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: a.id, setID: id, completed: true, now: now))
        let completed = state
        // Zero load is valid and must not be confused with zero repetitions.
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, weight: 0))
        XCTAssertEqual(state.active, completed.active)
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, reps: 0))
        XCTAssertNil(state.active?.exercises[0].sets[0].completedAt); XCTAssertNil(state.restUntil)
        XCTAssertTrue(state.active!.completedExercises(now: now).isEmpty)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, reps: 12))
        XCTAssertNil(state.active?.exercises[0].sets[0].completedAt)
        state.finishWorkout(now: now.addingTimeInterval(60))
        XCTAssertEqual(state.history[0].exercises.count, 6)
        XCTAssertTrue(state.history[0].completedExercises(now: now.addingTimeInterval(60)).isEmpty)
        XCTAssertNil(state.previousPerformance(for: a.name, now: now.addingTimeInterval(60)))
        XCTAssertEqual(state.history[0].exercises[1], plan[1])
    }
    func testZeroCorrectionOnSkippedCompletedSetRequiresRestoreAndFreshCompletion() {
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        let a = Exercise(name: "Seated row")
        var state = FitnessState(); state.startWorkout(exercises: [a], now: now.addingTimeInterval(-60))
        let id = a.sets[0].id
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: a.id, setID: id, completed: true, now: now))
        state.setRemainingSetsSkipped(exerciseID: a.id, skipped: true)
        let before = state
        XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: id, reps: 0, weight: -1))
        XCTAssertEqual(state, before)
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, reps: 0))
        XCTAssertEqual(state.active?.exercises[0].remainingSetsSkipped, true)
        XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: id, reps: 8))
        state.setRemainingSetsSkipped(exerciseID: a.id, skipped: false)
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, reps: 8))
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: a.id, setID: id, completed: true, now: now.addingTimeInterval(30)))
        let deadline = state.restUntil
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: a.sets[1].id, reps: 0))
        XCTAssertEqual(state.restUntil, deadline) // An already-pending row does not undo another completion.
    }
    func testReorderedIdentityEditsPersistWithoutChangingCompletionOrOtherState() throws {
        var a = Exercise(name: "Seated row"); let b = Exercise(name: "Leg press")
        let date = Date(timeIntervalSince1970: 2_000_000_000)
        a.sets[1].completedAt = date
        var state = FitnessState(); state.active = Workout(exercises: [b, a]); state.plannedExercises = [a, b]
        state.restUntil = date.addingTimeInterval(90); state.history = [Workout(exercises: [b])]
        let before = state
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: a.sets[1].id, reps: 12, weight: 60.5))
        XCTAssertEqual(state.active?.exercises[1].sets[1].reps, 12)
        XCTAssertEqual(state.active?.exercises[1].sets[1].weight, 60.5)
        XCTAssertEqual(state.active?.exercises[1].sets[1].completedAt, date)
        XCTAssertEqual(state.active?.exercises[0], b); XCTAssertEqual(state.active?.exercises[1].sets[0], a.sets[0])
        XCTAssertEqual(state.restUntil, before.restUntil); XCTAssertEqual(state.history, before.history)
        XCTAssertEqual(state.plannedExercises, before.plannedExercises)
        let restored = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(restored, state)
    }
    func testBoundsAndAtomicRejectionPreserveLastValidValues() {
        let a = Exercise(name: "Seated row"); let id = a.sets[0].id
        var state = FitnessState(); state.active = Workout(exercises: [a])
        for reps in [-1.0, 1.5, 1000, .infinity, .nan] {
            let before = state
            XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: id, reps: reps, weight: 20))
            XCTAssertEqual(state, before)
        }
        for weight in [-1.0, 10000, .infinity, .nan] {
            let before = state
            XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: id, reps: 10, weight: weight))
            XCTAssertEqual(state, before)
        }
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, reps: 999, weight: 9999))
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: id, reps: 0, weight: 0))
        XCTAssertEqual(state.active?.exercises[0].sets[0].reps, 0)
        XCTAssertEqual(state.active?.exercises[0].sets[0].weight, 0)
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: a.id, setID: id, completed: true))
    }
    func testSkippedPendingStaleAndEndedEditsAreNoOpsButCompletedCorrectionsRemain() {
        var a = Exercise(name: "Seated row"); a.sets[1].completedAt = Date(timeIntervalSince1970: 2_000_000_000)
        var state = FitnessState(); state.active = Workout(exercises: [a])
        state.setRemainingSetsSkipped(exerciseID: a.id, skipped: true)
        let skipped = state
        XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: a.sets[0].id, reps: 5)); XCTAssertEqual(state, skipped)
        XCTAssertTrue(state.editActiveSet(exerciseID: a.id, setID: a.sets[1].id, weight: 30))
        let saved = state
        XCTAssertFalse(state.editActiveSet(exerciseID: UUID(), setID: a.sets[1].id, weight: 40))
        XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: UUID(), weight: 40))
        XCTAssertFalse(state.editActiveSet(exerciseID: a.id, setID: a.sets[1].id)); XCTAssertEqual(state, saved)
        let b = Exercise(name: "Leg press"); state.active = Workout(exercises: [b])
        XCTAssertTrue(state.substituteActiveExercise(exerciseID: b.id, with: "Leg curl"))
        let replaced = state
        XCTAssertFalse(state.editActiveSet(exerciseID: b.id, setID: b.sets[0].id, weight: 50)); XCTAssertEqual(state, replaced)
        state.active = nil; let ended = state
        XCTAssertFalse(state.editActiveSet(exerciseID: b.id, setID: b.sets[0].id, reps: 8)); XCTAssertEqual(state, ended)
    }
}
