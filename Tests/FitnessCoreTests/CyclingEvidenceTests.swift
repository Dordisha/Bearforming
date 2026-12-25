import XCTest
@testable import FitnessCore

final class CyclingEvidenceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 2_000_000_000)
    private func record(age: Double) -> JourneyEntry {
        var entry = JourneyEntry(); entry.category = "Cycling"; entry.status = "completed"
        entry.approved = true; entry.originalRole = "user"; entry.date = now.addingTimeInterval(-age)
        entry.text = "Synthetic reviewed cycling record"; entry.originalText = "Synthetic source, quantities unknown"
        return entry
    }
    func testFullEvidenceIsOrderedFilteredAndPreservedAcrossReload() throws {
        let older = record(age: 172799), latest = record(age: 0), tied = record(age: 0)
        var advice = record(age: 10); advice.originalRole = "assistant"
        var pending = record(age: 10); pending.approved = false
        var planned = record(age: 10); planned.status = "planned"
        var state = FitnessState(); state.preparePreviewIfNeeded(now: now)
        state.entries = [older, advice, latest, pending, planned, tied, record(age: 172800), record(age: -1)]
        state.importSourceVariants = [ImportSourceVariant(record(age: 5))]
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        let before = state, evidence = state.recentCyclingEvidence(now: now)
        XCTAssertEqual(evidence, [latest, tied].sorted { $0.id.uuidString < $1.id.uuidString } + [older])
        XCTAssertEqual(state, before)
        XCTAssertEqual(state.plannedExercises?.count, 6)
        XCTAssertNil(evidence[0].durationMinutes); XCTAssertNil(evidence[0].cardioEffort)
        XCTAssertEqual(state.fullReviewRecord(for: evidence[0]), evidence[0])
        state.entries?.reverse()
        XCTAssertEqual(state.recentCyclingEvidence(now: now), evidence)
        XCTAssertTrue(state.recentCyclingEvidence(now: Date(timeIntervalSince1970: .nan)).isEmpty)
    }
    func testRevocationRemovesContextWithoutChangingStrengthDraft() throws {
        let original = record(age: 60)
        var state = FitnessState(); state.saveJourneyEntry(original); state.preparePreviewIfNeeded(now: now)
        let draft = state.plannedExercises
        var review = try XCTUnwrap(state.fullReviewRecord(for: state.recentCyclingEvidence(now: now)[0]))
        review.approved = false; state.saveJourneyEntry(review)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertTrue(state.recentCyclingEvidence(now: now).isEmpty)
        XCTAssertFalse(SessionPreviewSummary(state: state, now: now).explanation.contains("completed cycling"))
        XCTAssertFalse(TrainingPlan(state: state, now: now).explanation.contains("completed cycling"))
        XCTAssertEqual(state.plannedExercises, draft); XCTAssertTrue(state.history.isEmpty)
        XCTAssertEqual(state.entries?.first?.originalText, original.originalText)
        state.deleteJourneyEntry(review)
        XCTAssertNil(state.fullReviewRecord(for: review))
    }
}
