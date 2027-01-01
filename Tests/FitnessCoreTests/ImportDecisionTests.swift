import XCTest
@testable import FitnessCore

final class ImportDecisionTests: XCTestCase {
    private func fixture() -> (FitnessState, JourneyEntry) {
        var original = JourneyEntry(); original.sourceID = "synthetic:decision"
        original.originalText = "Synthetic workout plan"; original.text = "Explicit saved review"
        original.approved = true
        var alternative = original; alternative.originalText = "Synthetic changed workout; unknown amounts"
        var state = FitnessState(); state.entries = [original]; state.preparePreviewIfNeeded()
        state.stageImportedEntries([alternative])
        return (state, alternative)
    }
    func testKeepDecisionSurvivesPersistenceAndRepeatButNewEvidenceNeedsReview() throws {
        var (state, alternative) = fixture()
        let variant = ImportSourceVariant(alternative)
        let before = state
        XCTAssertEqual(state.sourceIDsNeedingComparison, [alternative.sourceID])
        XCTAssertTrue(state.keepSavedRecord(for: variant, keep: true))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let repository = StateRepository(url: directory.appendingPathComponent("state.json"))
        try repository.save(state); state = try repository.load()
        XCTAssertEqual(state.importSourceVariants?.first?.keptSavedRecord, true)
        XCTAssertTrue(state.sourceIDsNeedingComparison.isEmpty)
        let saved = state
        XCTAssertEqual(state.stageImportedEntries([alternative, alternative]).changedDuplicates, 2)
        XCTAssertEqual(state, saved)
        XCTAssertEqual(state.entries, before.entries)
        XCTAssertEqual(state.plannedExercises, before.plannedExercises)
        XCTAssertEqual(state.history, before.history)
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        XCTAssertEqual(SessionPreviewSummary(state: state, now: now).explanation, SessionPreviewSummary(state: before, now: now).explanation)
        alternative.originalRole = "assistant"
        state.stageImportedEntries([alternative])
        XCTAssertEqual(state.importSourceVariants?.count, 2)
        XCTAssertEqual(state.importSourceVariants?.first?.keptSavedRecord, true)
        XCTAssertNil(state.importSourceVariants?.last?.keptSavedRecord)
        XCTAssertEqual(state.sourceIDsNeedingComparison, [alternative.sourceID])
    }
    func testDecisionCanBeReopenedAndMissingOrDeletedVariantsCannotBeDecided() {
        var (state, alternative) = fixture()
        let variant = ImportSourceVariant(alternative)
        XCTAssertTrue(state.keepSavedRecord(for: variant, keep: true))
        XCTAssertTrue(state.keepSavedRecord(for: variant, keep: false))
        XCTAssertNil(state.importSourceVariants?.first?.keptSavedRecord)
        XCTAssertEqual(state.sourceIDsNeedingComparison, [alternative.sourceID])
        let before = state
        var missing = alternative; missing.originalTimestamp = 123
        XCTAssertFalse(state.keepSavedRecord(for: ImportSourceVariant(missing), keep: true))
        XCTAssertEqual(state, before)
        state.deleteJourneyEntry(state.entries!.first!)
        XCTAssertFalse(state.keepSavedRecord(for: variant, keep: true))
        XCTAssertTrue(state.importSourceVariants?.isEmpty == true)
        XCTAssertTrue(state.sourceIDsNeedingComparison.isEmpty)
        // Legacy orphan alternatives must not create an unreachable review task.
        state.importSourceVariants = [variant]
        XCTAssertTrue(state.sourceIDsNeedingComparison.isEmpty)
    }
    func testLegacyVariantDefaultsToUnreviewedAndIdentityIgnoresDecision() throws {
        let data = Data(#"{"sourceID":"synthetic:legacy","text":"Synthetic workout"}"#.utf8)
        let old = try JSONDecoder().decode(ImportSourceVariant.self, from: data)
        XCTAssertNil(old.keptSavedRecord)
        var decided = old; decided.keptSavedRecord = true
        XCTAssertTrue(old.hasSameSource(as: decided))
        XCTAssertNotEqual(old, decided)
        XCTAssertEqual(try JSONDecoder().decode(ImportSourceVariant.self, from: JSONEncoder().encode(decided)), decided)
    }
}
