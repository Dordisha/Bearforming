import XCTest
@testable import FitnessCore

final class ActiveSubstitutionTests: XCTestCase {
    func testSubstitutionUsesIdentityPreservesOtherRowsAndSurvivesReopen() throws {
        let first = Exercise(name: "Seated row"), second = Exercise(name: "Leg press")
        var state = FitnessState(); state.active = Workout(exercises: [second, first])
        state.plannedExercises = [first, second]; state.history = [Workout(exercises: [first])]
        let before = state
        XCTAssertTrue(state.substituteActiveExercise(exerciseID: first.id, with: "Lat pulldown"))
        XCTAssertEqual(state.active?.exercises[0], second)
        XCTAssertEqual(state.active?.exercises[1].name, "Lat pulldown")
        XCTAssertNotEqual(state.active?.exercises[1].id, first.id)
        XCTAssertTrue(state.active!.exercises[1].sets.allSatisfy { $0.completedAt == nil })
        XCTAssertEqual(state.active?.id, before.active?.id)
        XCTAssertEqual(state.plannedExercises, before.plannedExercises); XCTAssertEqual(state.history, before.history)
        let restored = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(restored, state)
        let saved = state
        XCTAssertFalse(state.substituteActiveExercise(exerciseID: first.id, with: "Leg curl"))
        XCTAssertEqual(state, saved)
    }
    func testCompletionOrSkipSinceMenuOpenedPreventsReplacement() {
        for completed in [true, false] {
            let exercise = Exercise(name: "Seated row")
            var state = FitnessState(); state.active = Workout(exercises: [exercise])
            if completed { state.active!.exercises[0].sets[0].completedAt = Date(timeIntervalSince1970: 4_000_000_000) }
            else { state.setRemainingSetsSkipped(exerciseID: exercise.id, skipped: true) }
            let before = state
            XCTAssertFalse(state.substituteActiveExercise(exerciseID: exercise.id, with: "Lat pulldown"))
            XCTAssertEqual(state, before)
        }
    }
    func testMissingInvalidSameNameAndFinishedSessionAreNoOps() {
        let exercise = Exercise(name: "Seated row")
        var state = FitnessState(); state.active = Workout(exercises: [exercise])
        for name in ["Seated row", "", "Invented movement"] {
            let before = state
            XCTAssertFalse(state.substituteActiveExercise(exerciseID: exercise.id, with: name))
            XCTAssertEqual(state, before)
        }
        let before = state
        XCTAssertFalse(state.substituteActiveExercise(exerciseID: UUID(), with: "Leg curl")); XCTAssertEqual(state, before)
        state.active = nil
        let ended = state
        XCTAssertFalse(state.substituteActiveExercise(exerciseID: exercise.id, with: "Leg curl")); XCTAssertEqual(state, ended)
    }
}
