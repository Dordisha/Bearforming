import XCTest
@testable import FitnessCore

final class RestSkipTests: XCTestCase {
    func testDisplayedRestCanBeSkippedAfterReloadWithoutChangingLoggedActivity() throws {
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        var state = FitnessState(); state.preparePreviewIfNeeded(now: now)
        state.startWorkout(exercises: state.plannedExercises!, now: now)
        let workout = try XCTUnwrap(state.active)
        let exercise = workout.exercises[0]
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: exercise.id, setID: exercise.sets[0].id, completed: true, now: now))
        let deadline = try XCTUnwrap(state.restUntil)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        var expected = state; expected.restUntil = nil
        XCTAssertTrue(state.skipRest(workoutID: workout.id, deadline: deadline))
        XCTAssertEqual(state, expected)
        XCTAssertFalse(state.skipRest(workoutID: workout.id, deadline: deadline))
        XCTAssertEqual(state, expected)
        XCTAssertEqual(state.active?.exercises.count, 6)
        XCTAssertEqual(state.active?.completedExercises(now: now).count, 1)
    }

    func testStaleSkipCannotClearNewerIntervalOrAnotherWorkout() throws {
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        var state = FitnessState(); state.active = Workout(exercises: [Exercise(name: "Seated row")])
        let workout = try XCTUnwrap(state.active), exercise = workout.exercises[0]
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: exercise.id, setID: exercise.sets[0].id, completed: true, now: now))
        let oldDeadline = try XCTUnwrap(state.restUntil)
        XCTAssertTrue(state.setActiveSetCompletion(exerciseID: exercise.id, setID: exercise.sets[1].id, completed: true, now: now.addingTimeInterval(20)))
        var before = state
        XCTAssertFalse(state.skipRest(workoutID: workout.id, deadline: oldDeadline))
        XCTAssertFalse(state.skipRest(workoutID: workout.id, deadline: Date(timeIntervalSince1970: .nan)))
        XCTAssertEqual(state, before)
        // A later session can have the same deadline; workout identity still matters.
        let newDeadline = try XCTUnwrap(state.restUntil)
        state.active = Workout(exercises: [Exercise(name: "Leg press")]); before = state
        XCTAssertFalse(state.skipRest(workoutID: workout.id, deadline: newDeadline))
        XCTAssertEqual(state, before)
        state.active = nil; before = state
        XCTAssertFalse(state.skipRest(workoutID: workout.id, deadline: newDeadline))
        XCTAssertEqual(state, before)
    }
}
