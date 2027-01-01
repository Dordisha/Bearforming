import XCTest
@testable import FitnessCore

final class ImportBatchTests: XCTestCase {
    func testLargeMixedBatchPreservesOrderDecisionsAndActivityAcrossReload() throws {
        let originals: [JourneyEntry] = (0..<1_000).map { index in
            var entry = JourneyEntry(); entry.sourceID = "synthetic:batch:\(index)"
            entry.originalText = "Synthetic planned gym activity \(index)"
            entry.text = "Saved review \(index)"; entry.approved = true
            entry.originalTimestamp = Double(index); entry.originalRole = "user"
            return entry
        }
        let alternatives = originals.map { entry -> JourneyEntry in
            var copy = entry; copy.originalText = "Alternative: " + entry.originalText!
            return copy
        }
        var state = FitnessState(); state.entries = originals
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        state.preparePreviewIfNeeded(now: now)
        let baseline = state
        XCTAssertEqual(state.stageImportedEntries(alternatives).changedDuplicates, 1_000)
        XCTAssertEqual(state.importSourceVariants, alternatives.map(ImportSourceVariant.init))
        XCTAssertTrue(state.keepSavedRecord(for: ImportSourceVariant(alternatives[0]), keep: true))
        XCTAssertTrue(state.keepSavedRecord(for: ImportSourceVariant(alternatives[999]), keep: true))
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        let saved = state
        let summary = state.stageImportedEntries(Array(alternatives.reversed()) + originals + alternatives)
        XCTAssertEqual(summary.added, 0); XCTAssertEqual(summary.duplicates, 3_000)
        XCTAssertEqual(summary.changedDuplicates, 2_000); XCTAssertEqual(summary.invalid, 0)
        XCTAssertEqual(state, saved)
        XCTAssertEqual(SessionPreviewSummary(state: state, now: now).explanation, SessionPreviewSummary(state: baseline, now: now).explanation)
        var activity = state; activity.importSourceVariants = nil
        XCTAssertEqual(activity, baseline)
    }
    func testSourceIdentityKeepsMissingAndDistinctProvenanceSeparate() {
        var original = JourneyEntry(); original.sourceID = "synthetic:identity"
        original.originalText = "Original synthetic workout"
        var seed = original; seed.originalText = "Alternative synthetic workout"
        var changed = seed; changed.originalTimestamp = 0
        var role = seed; role.originalRole = "assistant"
        var parent = seed; parent.originalParentSourceID = "synthetic:parent"
        var text = seed; text.originalText = nil
        var second = original; second.sourceID = "synthetic:other"
        var otherAlternative = seed; otherAlternative.sourceID = second.sourceID
        let alternatives = [seed, changed, role, parent, text, otherAlternative]
        var state = FitnessState(); state.entries = [original, second]
        let summary = state.stageImportedEntries(alternatives + alternatives)
        XCTAssertEqual(summary.changedDuplicates, 12)
        XCTAssertEqual(state.importSourceVariants, alternatives.map(ImportSourceVariant.init))
        XCTAssertEqual(state.entries, [original, second])
        XCTAssertTrue(state.keepSavedRecord(for: ImportSourceVariant(seed), keep: true))
        let saved = state
        state.stageImportedEntries(alternatives)
        XCTAssertEqual(state, saved)
    }
}
