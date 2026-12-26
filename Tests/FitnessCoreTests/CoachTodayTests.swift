import XCTest
@testable import FitnessCore

final class CoachTodayTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 2_000_000_000)
    func testCoachUsesAuthoredDraftIncludingEmptyDraftAcrossReload() throws {
        var state = FitnessState(); state.preparePreviewIfNeeded(now: now)
        state.plannedExercises![0].name = "Synthetic custom movement"
        state.plannedExercises![0].sets.removeLast()
        var profile = TrainingProfile(); profile.focus = "Lower"; profile.minutes = 15
        state.profile = profile
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        let before = state, response = state.coachTodayResponse(now: now)
        XCTAssertTrue(response.contains("Synthetic custom movement"))
        XCTAssertTrue(response.contains("6 exercises · 17 planned sets"))
        XCTAssertTrue(response.contains(SessionPreviewSummary(state: state, now: now).explanation))
        XCTAssertFalse(response.contains("Unsaved suggestion")); XCTAssertEqual(state, before)
        state.plannedExercises = []
        XCTAssertTrue(state.coachTodayResponse(now: now).contains("saved workout is empty"))
        XCTAssertFalse(state.coachTodayResponse(now: now).contains("Unsaved suggestion"))
        state.plannedExercises = nil
        XCTAssertTrue(state.coachTodayResponse(now: now).contains("Unsaved suggestion"))
        XCTAssertNil(state.plannedExercises)
    }
    func testRecoveryActiveSessionsAndPainTakePriorityWithoutInventingActivity() throws {
        var state = FitnessState(); state.preparePreviewIfNeeded(now: now)
        let draft = state.plannedExercises
        state.chooseRecovery(now: now)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertTrue(state.coachTodayResponse(now: now).contains("Rest / recovery is selected"))
        state.returnToTraining(); state.startCardio(category: "Cycling", now: now)
        XCTAssertTrue(state.coachTodayResponse(now: now).contains("cardio session in progress"))
        state.discardCardio(); state.startWorkout(exercises: draft!, now: now)
        XCTAssertTrue(state.coachTodayResponse(now: now).contains("strength workout in progress"))
        var profile = TrainingProfile(); profile.readiness = "Pain or unwell"; state.profile = profile
        let before = state
        XCTAssertTrue(state.coachTodayResponse(now: now).contains("Pause training"))
        XCTAssertEqual(state, before); XCTAssertTrue(state.history.isEmpty)
        XCTAssertTrue(state.active!.completedExercises(now: now).isEmpty)
    }
}
