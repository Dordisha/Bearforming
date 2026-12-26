import XCTest
@testable import FitnessCore

final class ImportSourceVariantTests: XCTestCase {
    func testVariantsPersistDeduplicateAndNeverBecomePlanningEvidence() throws {
        var original = JourneyEntry()
        original.sourceID = "synthetic:message"; original.originalText = "Synthetic gym plan"
        original.text = "Owner review"; original.approved = true; original.status = "planned"
        var state = FitnessState(); state.entries = [original]
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        state.preparePreviewIfNeeded(now: now)
        let before = state
        var alternative = original
        alternative.originalText = "Synthetic cycling completed; unknown duration"
        alternative.originalRole = "assistant"; alternative.originalTimestamp = nil
        alternative.category = "Cycling"; alternative.status = "completed"; alternative.approved = true
        XCTAssertEqual(state.stageImportedEntries([alternative, alternative]).changedDuplicates, 2)
        XCTAssertEqual(state.importSourceVariants, [ImportSourceVariant(alternative)])
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let repository = StateRepository(url: folder.appendingPathComponent("state.json"))
        try repository.save(state); state = try repository.load()
        let saved = state
        XCTAssertEqual(state.stageImportedEntries([alternative]).added, 0)
        XCTAssertEqual(state, saved)
        XCTAssertEqual(state.entries, before.entries)
        XCTAssertEqual(state.reviewedFamiliarExerciseNames(now: now), before.reviewedFamiliarExerciseNames(now: now))
        XCTAssertEqual(TrainingPlan(state: state, now: now).names, TrainingPlan(state: before, now: now).names)
        XCTAssertEqual(SessionPreviewSummary(state: state, now: now).explanation, SessionPreviewSummary(state: before, now: now).explanation)
        var withoutVariants = state; withoutVariants.importSourceVariants = nil
        XCTAssertEqual(withoutVariants, before)
        alternative.originalRole = "user"
        XCTAssertEqual(state.stageImportedEntries([alternative]).changedDuplicates, 1)
        XCTAssertEqual(state.importSourceVariants?.count, 2)
    }

    func testDeletingRecordRemovesOnlyItsAlternatives() {
        var first = JourneyEntry(); first.sourceID = "synthetic:first"; first.originalText = "Original"
        var second = JourneyEntry(); second.sourceID = "synthetic:second"; second.originalText = "Original"
        var state = FitnessState(); state.entries = [first, second]
        var changedFirst = first; changedFirst.originalText = "Alternative"
        var changedSecond = second; changedSecond.originalText = "Alternative"
        state.stageImportedEntries([changedFirst, changedSecond])
        state.deleteJourneyEntry(first)
        XCTAssertEqual(state.entries, [second])
        XCTAssertEqual(state.importSourceVariants, [ImportSourceVariant(changedSecond)])
        state.deleteJourneyEntry(second)
        XCTAssertTrue(state.importSourceVariants?.isEmpty == true)
    }

    func testLegacyStateLoadsWithoutVariantsAndReviewSavePreservesAlternatives() throws {
        var state = try JSONDecoder().decode(FitnessState.self, from: Data(#"{"schemaVersion":1,"history":[]}"#.utf8))
        XCTAssertNil(state.importSourceVariants)
        var entry = JourneyEntry(); entry.sourceID = "synthetic:legacy"
        state.stageImportedEntries([entry])
        var changed = entry; changed.originalText = "Synthetic gym alternative"
        state.stageImportedEntries([changed])
        entry.text = "Explicit reviewed text"; entry.approved = true
        state.saveJourneyEntry(entry)
        XCTAssertEqual(state.entries?.first?.text, entry.text)
        XCTAssertEqual(state.importSourceVariants, [ImportSourceVariant(changed)])
    }
}
