import XCTest
@testable import FitnessCore

final class SetCompletionTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 2_000_000_000)
    func testCompleteRepeatUndoAndRecompletePersistWithoutRestartingOnRepeat() throws {
        let exercise = Exercise(name: "Seated row"); let id = exercise.sets[0].id
        var state = FitnessState(); state.active = Workout(exercises: [exercise]); state.plannedExercises = [exercise]
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: exercise.id, setID: id, completed: true, now: now))
        XCTAssertEqual(state.restUntil, now.addingTimeInterval(90))
        let saved = state
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: exercise.id, setID: id, completed: true, now: now.addingTimeInterval(10)))
        XCTAssertEqual(state, saved)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(state, saved)
        state.setRemainingSetsSkipped(exerciseID: exercise.id, skipped: true)
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: exercise.id, setID: id, completed: false, now: now))
        XCTAssertNil(state.restUntil)
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: exercise.id, setID: id, completed: true, now: now))
        state.setRemainingSetsSkipped(exerciseID: exercise.id, skipped: false)
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: exercise.id, setID: id, completed: true, now: now.addingTimeInterval(20)))
        XCTAssertEqual(state.active?.exercises[0].sets[0].completedAt, now.addingTimeInterval(20))
        XCTAssertEqual(state.plannedExercises, [exercise]); XCTAssertTrue(state.history.isEmpty)
    }
    func testReorderedRowsResolveByIdentityAndStaleReplacementCannotComplete() {
        let a = Exercise(name: "Seated row"), b = Exercise(name: "Leg press")
        var state = FitnessState(); state.active = Workout(exercises: [b, a])
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: a.id, setID: a.sets[1].id, completed: true, now: now))
        XCTAssertEqual(state.active?.exercises[0], b)
        XCTAssertNil(state.active?.exercises[1].sets[0].completedAt)
        XCTAssertEqual(state.active?.exercises[1].sets[1].completedAt, now)
        XCTAssertTrue(state.substituteActiveExercise(exerciseID: b.id, with: "Leg curl"))
        let saved = state
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: b.id, setID: b.sets[0].id, completed: true, now: now))
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: a.id, setID: UUID(), completed: true, now: now))
        XCTAssertEqual(state, saved)
    }
    func testInvalidOrSkippedCompletionAndEndedWorkoutAreNoOps() {
        let edits: [(inout Exercise) -> Void] = [
            { $0.remainingSetsSkipped = true }, { $0.sets[0].reps = 0 },
            { $0.sets[0].reps = 1000 }, { $0.sets[0].weight = -1 },
            { $0.sets[0].weight = 10000 }, { $0.sets[0].weight = .infinity }
        ]
        for edit in edits {
            var exercise = Exercise(name: "Seated row"); edit(&exercise)
            var state = FitnessState(); state.active = Workout(exercises: [exercise]); state.restUntil = now
            let saved = state
            XCTAssertFalse(state.setActiveSetCompletion(exerciseID: exercise.id, setID: exercise.sets[0].id, completed: true, now: now))
            XCTAssertEqual(state, saved)
        }
        let exercise = Exercise(name: "Seated row")
        var state = FitnessState(); state.active = Workout(exercises: [exercise])
        let saved = state
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: exercise.id, setID: exercise.sets[0].id, completed: true, now: Date(timeIntervalSince1970: .nan)))
        XCTAssertEqual(state, saved)
        state.active = nil
        XCTAssertFalse(state.setActiveSetCompletion(exerciseID: exercise.id, setID: exercise.sets[0].id, completed: true, now: now))
        XCTAssertNil(state.restUntil)
    }
}
