import XCTest
@testable import FitnessCore

final class ReviewRevocationTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 2_000_000_000)
    private func record() -> JourneyEntry {
        var row = LiftingOccurrence(); row.day = "2030-04-11"; row.movement = "Synthetic seated row"; row.status = "completed"
        row.matchCatalogExercise("Seated row")
        var set = LiftingSetReview(); set.repsText = "8"; set.loadText = "20"; set.unit = "kg"
        row.reviewedSets = [set]; XCTAssertTrue(row.confirmQuantities(now: now))
        XCTAssertTrue(row.setFamiliarityUse(true, now: now))
        var entry = JourneyEntry(); entry.category = "Lifting"; entry.status = "completed"; entry.approved = true
        entry.originalRole = "user"; entry.originalText = "Synthetic completed row; explicitly reviewed quantities"
        entry.liftingOccurrences = [row]; return entry
    }
    func testParentRevocationPersistsAndReapprovalRequiresFreshConfirmationAndOptIn() throws {
        let revoke: [(inout JourneyEntry) -> Void] = [
            { $0.approved = false }, { $0.status = "planned" },
            { $0.category = "Cycling" }, { $0.originalRole = "assistant" }
        ]
        for edit in revoke {
            let original = record()
            var state = FitnessState(); state.saveJourneyEntry(original); state.preparePreviewIfNeeded(now: now)
            let draft = state.plannedExercises
            var changed = original; edit(&changed); state.saveJourneyEntry(changed)
            state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
            var restored = try XCTUnwrap(state.entries?.first)
            XCTAssertFalse(restored.liftingOccurrences![0].quantitiesAreConfirmed)
            XCTAssertNil(restored.liftingOccurrences![0].useForFamiliarity)
            XCTAssertEqual(restored.liftingOccurrences![0].reviewedSets, original.liftingOccurrences![0].reviewedSets)
            XCTAssertEqual(restored.originalText, original.originalText)
            restored.approved = true; restored.status = "completed"; restored.category = "Lifting"; restored.originalRole = "user"
            state.saveJourneyEntry(restored)
            XCTAssertTrue(state.reviewedFamiliarExerciseNames(now: now).isEmpty)
            XCTAssertTrue(restored.liftingOccurrences![0].confirmQuantities(now: now))
            state.saveJourneyEntry(restored)
            XCTAssertTrue(state.reviewedFamiliarExerciseNames(now: now).isEmpty)
            XCTAssertTrue(restored.liftingOccurrences![0].setFamiliarityUse(true, now: now))
            state.saveJourneyEntry(restored)
            XCTAssertEqual(state.reviewedFamiliarExerciseNames(now: now), ["Seated row"])
            XCTAssertEqual(state.plannedExercises, draft); XCTAssertTrue(state.history.isEmpty)
        }
    }
    func testEligibleSavePreservesConfirmationAndNewUnreviewedSaveClearsIt() {
        let original = record()
        var state = FitnessState(); state.saveJourneyEntry(original)
        XCTAssertEqual(state.entries?.first, original)
        var new = original; new.id = UUID(); new.approved = false
        state.saveJourneyEntry(new)
        XCTAssertEqual(state.entries?.first, original)
        XCTAssertFalse(state.entries!.last!.liftingOccurrences![0].quantitiesAreConfirmed)
        XCTAssertNil(state.entries!.last!.liftingOccurrences![0].useForFamiliarity)
    }
}
