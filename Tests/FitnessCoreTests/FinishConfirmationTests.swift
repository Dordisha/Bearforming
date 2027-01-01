import XCTest
@testable import FitnessCore

final class FinishConfirmationTests: XCTestCase {
    func testMatchingConfirmationSavesPartialPlanOnceAcrossReload() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var exercises = (1...6).map { Exercise(name: "Synthetic movement \($0)") }
        exercises[0].sets[0].completedAt = now.addingTimeInterval(-10)
        exercises[1].remainingSetsSkipped = true
        var state = FitnessState(); state.startWorkout(exercises: exercises, now: now.addingTimeInterval(-60))
        let id = state.active!.id
        state.restUntil = now.addingTimeInterval(80)
        XCTAssertTrue(state.finishWorkout(workoutID: id, now: now))
        XCTAssertNil(state.active); XCTAssertNil(state.restUntil)
        XCTAssertEqual(state.history.count, 1)
        XCTAssertEqual(state.history[0].exercises, exercises)
        XCTAssertEqual(state.history[0].finishedAt, now)
        XCTAssertEqual(state.history[0].completedExercises(now: now).count, 1)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        let saved = state
        XCTAssertFalse(state.finishWorkout(workoutID: id, now: now.addingTimeInterval(30)))
        XCTAssertEqual(state, saved)
    }

    func testOldConfirmationCannotFinishNextSessionEvenWhenExercisesAreReused() {
        let exercises = [Exercise(name: "Seated row")]
        var state = FitnessState(); state.startWorkout(exercises: exercises)
        let oldID = state.active!.id
        XCTAssertTrue(state.finishWorkout(workoutID: oldID))
        state.startWorkout(exercises: exercises)
        state.restUntil = Date(timeIntervalSince1970: 1_800_000_000)
        let next = state
        XCTAssertFalse(state.finishWorkout(workoutID: oldID))
        XCTAssertFalse(state.finishWorkout(workoutID: UUID()))
        XCTAssertEqual(state, next)
        XCTAssertTrue(state.finishWorkout(workoutID: next.active!.id))
        XCTAssertEqual(state.history.count, 2)
        XCTAssertEqual(state.history.last?.id, next.active?.id)
    }
}
