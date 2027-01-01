import XCTest
@testable import FitnessCore

final class AlternativeDraftTests: XCTestCase {
    func testSelectedSourceSurvivesEditsReimportAndLegacyReload() throws {
        var original = JourneyEntry(); original.sourceID = "synthetic:provenance"
        original.originalRole = "user"; original.originalText = "Synthetic original"
        var alternative = original; alternative.originalText = "Synthetic correction"
        alternative.originalTimestamp = 1234; alternative.originalParentSourceID = "synthetic:parent"
        let variant = ImportSourceVariant(alternative)
        var state = FitnessState(); state.entries = [original]; state.stageImportedEntries([alternative])
        var draft = try XCTUnwrap(variant.reviewDraft(from: original))
        draft.text = "Synthetic later review edit"; state.saveJourneyEntry(draft)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        state.stageImportedEntries([alternative])
        let saved = try XCTUnwrap(state.entries?.first)
        XCTAssertEqual(saved.adoptedTextSource, variant)
        XCTAssertEqual(saved.text, draft.text); XCTAssertEqual(saved.originalText, original.originalText)
        XCTAssertFalse(saved.approved); XCTAssertTrue(state.history.isEmpty)
        var second = alternative; second.originalText = "Synthetic second correction"
        let next = try XCTUnwrap(ImportSourceVariant(second).reviewDraft(from: saved))
        XCTAssertEqual(next.adoptedTextSource?.text, second.originalText)
        XCTAssertEqual(next.originalText, original.originalText)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(saved)) as? [String: Any])
        json.removeValue(forKey: "adoptedTextSource")
        let legacy = try JSONDecoder().decode(JourneyEntry.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(legacy.adoptedTextSource); XCTAssertEqual(legacy.text, saved.text)
    }
    func testTextAdoptionPreservesOriginalAndRequiresFreshReviewAcrossReload() throws {
        var entry = JourneyEntry(); entry.sourceID = "synthetic:message"
        entry.originalRole = "user"; entry.originalText = "Synthetic original"
        entry.text = "Saved review edit"; entry.approved = true; entry.status = "completed"
        entry.durationMinutes = 20; entry.cardioEffort = "Hard"
        var row = LiftingOccurrence(); row.movement = "Synthetic movement"
        row.day = "2020-01-01"; row.status = "completed"; row.matchCatalogExercise("Seated row")
        var set = LiftingSetReview(); set.repsText = "8"; set.loadText = "20"; set.unit = "kg"
        row.reviewedSets = [set]; XCTAssertTrue(row.confirmQuantities()); XCTAssertTrue(row.setFamiliarityUse(true))
        entry.liftingOccurrences = [row]
        var alternative = entry; alternative.originalText = "Synthetic correction; amounts unknown"
        let variant = ImportSourceVariant(alternative)
        var state = FitnessState(); state.preparePreviewIfNeeded()
        state.entries = [entry]; state.stageImportedEntries([alternative])
        let before = state
        let draft = try XCTUnwrap(variant.reviewDraft(from: entry))
        XCTAssertEqual(state, before)
        XCTAssertEqual(draft.text, alternative.originalText)
        XCTAssertEqual(draft.id, entry.id); XCTAssertEqual(draft.date, entry.date)
        XCTAssertEqual(draft.originalText, entry.originalText)
        XCTAssertFalse(draft.approved); XCTAssertNil(draft.durationMinutes); XCTAssertNil(draft.cardioEffort)
        XCTAssertEqual(draft.liftingOccurrences?.first?.movement, row.movement)
        XCTAssertEqual(draft.liftingOccurrences?.first?.reviewedSets, row.reviewedSets)
        XCTAssertEqual(draft.liftingOccurrences?.first?.quantitiesAreConfirmed, false)
        XCTAssertNil(draft.liftingOccurrences?.first?.useForFamiliarity)
        state.saveJourneyEntry(draft)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        state.stageImportedEntries([alternative])
        XCTAssertEqual(state.entries?.count, 1); XCTAssertEqual(state.entries?.first?.text, draft.text)
        XCTAssertEqual(state.entries?.first?.approved, false)
        XCTAssertEqual(state.plannedExercises, before.plannedExercises)
        XCTAssertTrue(state.reviewedFamiliarExerciseNames().isEmpty)
    }
    func testUnmatchedNonOwnerAndEmptyAlternativesCannotSupplyReviewText() {
        var entry = JourneyEntry(); entry.sourceID = "synthetic:one"; entry.originalRole = "user"
        for kind in 0..<4 {
            var other = entry; other.originalText = "Synthetic alternative"
            switch kind {
            case 0: other.sourceID = "synthetic:two"
            case 1: other.originalRole = "assistant"
            case 2: other.originalText = " \n "
            default: entry.originalRole = nil
            }
            XCTAssertNil(ImportSourceVariant(other).reviewDraft(from: entry))
        }
    }
}
