import XCTest
@testable import FitnessCore

final class ActiveAdditionTests: XCTestCase {
    func testAddingAfterReorderPersistsOnlyPendingWorkAndPreservesPlan() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var first = Exercise(name: "Seated row")
        first.sets[0].completedAt = now
        let second = Exercise(name: "Leg press")
        let plan = [first, second] + ["Lat pulldown", "Leg curl", "Dumbbell bench press", "Leg extension"].map { Exercise(name: $0) }
        var state = FitnessState()
        state.active = Workout(exercises: plan)
        let workoutID = state.active!.id
        state.plannedExercises = plan
        state.history = [Workout(exercises: [second])]
        state.restUntil = now.addingTimeInterval(90)
        state.active?.exercises.swapAt(0, 1)
        let before = state
        XCTAssertTrue(state.addActiveSet(workoutID: workoutID, exerciseID: first.id))
        XCTAssertTrue(state.addActiveExercise(workoutID: workoutID, name: "  Custom cable movement\n"))
        XCTAssertEqual(state.active?.exercises[0], second)
        XCTAssertEqual(Array(state.active!.exercises[1].sets.prefix(3)), first.sets)
        XCTAssertEqual(state.active?.exercises[1].sets.count, 4)
        XCTAssertNil(state.active?.exercises[1].sets.last?.completedAt)
        XCTAssertEqual(state.active?.exercises.count, 7)
        XCTAssertEqual(state.active?.exercises[6].name, "Custom cable movement")
        XCTAssertEqual(state.active?.exercises[6].sets.count, 3)
        XCTAssertTrue(state.active!.exercises[6].sets.allSatisfy { $0.completedAt == nil })
        XCTAssertEqual(state.active?.completedExercises(now: now), before.active?.completedExercises(now: now))
        XCTAssertEqual(state.plannedExercises, before.plannedExercises)
        XCTAssertEqual(state.history, before.history)
        XCTAssertEqual(state.restUntil, before.restUntil)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("state.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        try StateRepository(url: url).save(state)
        XCTAssertEqual(try StateRepository(url: url).load(), state)
    }

    func testSkipRestoreReplacementAndRemovalAreCheckedAtAddTime() {
        let exercise = Exercise(name: "Seated row")
        var state = FitnessState(); state.active = Workout(exercises: [exercise])
        let workoutID = state.active!.id
        state.setRemainingSetsSkipped(exerciseID: exercise.id, skipped: true)
        let skipped = state
        XCTAssertFalse(state.addActiveSet(workoutID: workoutID, exerciseID: exercise.id))
        XCTAssertEqual(state, skipped)
        state.setRemainingSetsSkipped(exerciseID: exercise.id, skipped: false)
        XCTAssertTrue(state.addActiveSet(workoutID: workoutID, exerciseID: exercise.id))
        XCTAssertTrue(state.substituteActiveExercise(exerciseID: exercise.id, with: "Lat pulldown"))
        let substituted = state
        XCTAssertFalse(state.addActiveSet(workoutID: workoutID, exerciseID: exercise.id))
        XCTAssertEqual(state, substituted)
        let replacementID = state.active!.exercises[0].id
        state.active?.exercises.removeAll()
        let removed = state
        XCTAssertFalse(state.addActiveSet(workoutID: workoutID, exerciseID: replacementID))
        XCTAssertEqual(state, removed)
    }

    func testDelayedAddsCannotReachEndedOrNextSessionEvenWithReusedExerciseID() {
        let exercise = Exercise(name: "Seated row")
        var state = FitnessState(); state.active = Workout(exercises: [exercise])
        let oldID = state.active!.id
        for name in ["", " \n\t"] {
            let before = state
            XCTAssertFalse(state.addActiveExercise(workoutID: oldID, name: name))
            XCTAssertEqual(state, before)
        }
        state.finishWorkout()
        let ended = state
        XCTAssertFalse(state.addActiveSet(workoutID: oldID, exerciseID: exercise.id))
        XCTAssertFalse(state.addActiveExercise(workoutID: oldID, name: "Custom movement"))
        XCTAssertEqual(state, ended)
        state.startWorkout(exercises: [exercise])
        let next = state
        XCTAssertNotEqual(state.active?.id, oldID)
        XCTAssertFalse(state.addActiveSet(workoutID: oldID, exerciseID: exercise.id))
        XCTAssertFalse(state.addActiveExercise(workoutID: oldID, name: "Custom movement"))
        XCTAssertEqual(state, next)
        XCTAssertTrue(state.addActiveSet(workoutID: state.active!.id, exerciseID: exercise.id))
    }
}
