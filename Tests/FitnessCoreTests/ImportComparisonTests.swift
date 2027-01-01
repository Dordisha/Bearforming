import XCTest
@testable import FitnessCore

final class ImportComparisonTests: XCTestCase {
    func testComparisonUsesOriginalEvidenceDespiteEditedReviewAndDecision() throws {
        var original = JourneyEntry(); original.sourceID = "synthetic:comparison"
        original.originalText = "Synthetic workout plan"; original.originalTimestamp = 1_000
        original.originalRole = "user"; original.originalParentSourceID = "synthetic:parent"
        var alternative = original
        alternative.originalText = "Synthetic completed movement; quantities unknown"
        alternative.originalTimestamp = 2_000; alternative.originalRole = "assistant"
        alternative.originalParentSourceID = "synthetic:other"
        var variant = ImportSourceVariant(alternative); variant.keptSavedRecord = true
        let expected = ["message text", "message date", "author", "reply link"]
        XCTAssertEqual(variant.differences(from: original), expected)
        original.text = alternative.originalText!; original.date = Date(timeIntervalSince1970: 2_000)
        original.status = "completed"; original.approved = true; original.category = "Lifting"
        XCTAssertEqual(variant.differences(from: original), expected)
        let restored = try JSONDecoder().decode(ImportSourceVariant.self, from: JSONEncoder().encode(variant))
        XCTAssertEqual(restored.differences(from: original), expected)
    }
    func testMissingProvenanceStaysDistinctFromKnownValues() {
        var original = JourneyEntry(); original.sourceID = "synthetic:unknown"
        XCTAssertEqual(ImportSourceVariant(original).differences(from: original), [])
        var changed = original; changed.originalTimestamp = 0
        XCTAssertEqual(ImportSourceVariant(changed).differences(from: original), ["message date"])
        XCTAssertEqual(ImportSourceVariant(original).differences(from: changed), ["message date"])
        changed = original; changed.originalText = ""
        XCTAssertEqual(ImportSourceVariant(changed).differences(from: original), ["message text"])
        changed = original; changed.originalRole = "unknown"
        XCTAssertEqual(ImportSourceVariant(changed).differences(from: original), ["author"])
        changed = original; changed.originalParentSourceID = "synthetic:parent"
        XCTAssertEqual(ImportSourceVariant(changed).differences(from: original), ["reply link"])
    }
    func testUnrelatedIdentityIsNotComparedAndComparisonDoesNotMutateState() {
        var entry = JourneyEntry(); entry.sourceID = "synthetic:one"
        var unrelated = entry; unrelated.sourceID = "synthetic:two"
        XCTAssertNil(ImportSourceVariant(unrelated).differences(from: entry))
        var state = FitnessState(); state.entries = [entry]; state.preparePreviewIfNeeded()
        var alternative = entry; alternative.originalText = "Synthetic changed gym source"
        state.stageImportedEntries([alternative])
        let before = state
        XCTAssertEqual(state.importSourceVariants?.first?.differences(from: entry), ["message text"])
        XCTAssertEqual(state, before)
    }
}
