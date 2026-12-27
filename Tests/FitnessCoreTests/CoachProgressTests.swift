import XCTest
@testable import FitnessCore

final class CoachProgressTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 2_000_000_000)
    func workout() -> Workout {
        var done = LoggedSet(); done.completedAt = now.addingTimeInterval(-30)
        var movement = Exercise(name: "Synthetic movement", sets: [done, LoggedSet()])
        movement.remainingSetsSkipped = true
        var result = Workout(exercises: [movement, Exercise(name: "Planned movement")])
        result.startedAt = now.addingTimeInterval(-60); result.finishedAt = now
        return result
    }
    func testProgressCountsPartialCompletedActivityAcrossReloadWithoutChangingPlan() throws {
        var state = FitnessState(); state.preparePreviewIfNeeded(now: now)
        state.history = [workout()]
        var empty = workout(); empty.exercises = [Exercise(name: "Unperformed")]
        state.history.append(empty); state.active = workout()
        var entry = JourneyEntry(); entry.approved = true; entry.status = "completed"
        entry.text = "Synthetic imported note"; state.entries = [entry]
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        let before = state
        XCTAssertTrue(state.coachProgressResponse(now: now).contains("1 finished sessions with completed activity and 1 completed sets"))
        XCTAssertEqual(state, before); XCTAssertEqual(state.plannedExercises?.count, 6)
    }
    func testProgressExcludesInvalidSessionAndSetDates() {
        for kind in 0..<7 {
            var record = workout()
            switch kind {
            case 0: record.finishedAt = nil
            case 1: record.finishedAt = now.addingTimeInterval(1)
            case 2: record.finishedAt = now.addingTimeInterval(-61)
            case 3: record.exercises[0].sets[0].completedAt = now.addingTimeInterval(1)
            case 4: record.exercises[0].sets[0].completedAt = now.addingTimeInterval(-61)
            case 5: record.exercises[0].sets[0].completedAt = Date(timeIntervalSince1970: -.infinity)
            default: record.startedAt = Date(timeIntervalSince1970: .nan)
            }
            var state = FitnessState(); state.history = [record]
            XCTAssertTrue(state.coachProgressResponse(now: now).contains("0 finished sessions with completed activity and 0 completed sets"))
        }
        var state = FitnessState(); state.history = [workout()]
        XCTAssertTrue(state.coachProgressResponse(now: Date(timeIntervalSince1970: .nan)).contains("unavailable"))
    }
}
