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
    func testNarrativeCorrectionRevokesQuantitiesAcrossReloadAndRevertWithoutLosingEvidence() throws {
        var original = record(); original.text = "Synthetic reviewed session: row and an unquantified movement."
        var unknown = LiftingOccurrence(); unknown.day = "2030-04-12"
        unknown.movement = "Synthetic movement with unknown amounts"; unknown.status = "completed"
        original.liftingOccurrences!.append(unknown)
        let unrelated = record()
        var state = FitnessState(); state.entries = [original, unrelated]
        state.preparePreviewIfNeeded(now: now)
        state.active = Workout(exercises: state.plannedExercises ?? [])
        let before = state
        var corrected = original; corrected.text = "Synthetic owner correction: the second day is still unquantified. Recheck the first day."
        XCTAssertTrue(state.liftingReviewNeedsReconfirmation(corrected))
        // A direct caller carrying old confirmation cannot bypass the save-time gate.
        state.saveJourneyEntry(corrected)
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let repository = StateRepository(url: directory.appendingPathComponent("state.json"))
        try repository.save(state); state = try repository.load()
        var saved = try XCTUnwrap(state.entries?.first)
        XCTAssertEqual(saved.text, corrected.text); XCTAssertTrue(saved.approved)
        XCTAssertEqual(ImportSourceVariant(saved), ImportSourceVariant(original))
        XCTAssertEqual(saved.liftingOccurrences?.map(\.id), original.liftingOccurrences?.map(\.id))
        XCTAssertEqual(saved.liftingOccurrences?[0].reviewedSets, original.liftingOccurrences?[0].reviewedSets)
        XCTAssertEqual(saved.liftingOccurrences?[1], unknown)
        XCTAssertFalse(saved.liftingOccurrences![0].quantitiesAreConfirmed)
        XCTAssertNil(saved.liftingOccurrences![0].useForFamiliarity)
        XCTAssertFalse(state.liftingReviewNeedsReconfirmation(saved))
        XCTAssertFalse(state.reviewedLiftingEvidence(for: "Seated row", now: now).contains { $0.id == original.id })
        XCTAssertEqual(state.entries?.last, unrelated)
        XCTAssertEqual(state.active, before.active); XCTAssertEqual(state.plannedExercises, before.plannedExercises)
        XCTAssertEqual(state.history, before.history); XCTAssertEqual(state.restUntil, before.restUntil)
        saved.text = original.text; state.saveJourneyEntry(saved)
        saved = try XCTUnwrap(state.entries?.first)
        XCTAssertFalse(saved.liftingOccurrences![0].quantitiesAreConfirmed)
        XCTAssertTrue(saved.liftingOccurrences![0].confirmQuantities(now: now))
        XCTAssertTrue(saved.liftingOccurrences![0].setFamiliarityUse(true, now: now))
        XCTAssertFalse(saved.liftingOccurrences![1].confirmQuantities(now: now))
        state.saveJourneyEntry(saved)
        XCTAssertTrue(state.entries![0].liftingOccurrences![0].quantitiesAreConfirmed)
        XCTAssertEqual(state.entries![0].liftingOccurrences![0].useForFamiliarity, true)
        XCTAssertNil(state.entries![0].liftingOccurrences![1].reviewedSets)
    }
    func testRecordDateAndAlternativeComparisonDoNotInvalidateUnchangedNarrative() {
        var original = record(); original.text = "Synthetic reviewed narrative"
        var state = FitnessState(); state.saveJourneyEntry(original)
        var changed = original; changed.date = now
        XCTAssertFalse(state.liftingReviewNeedsReconfirmation(changed))
        state.saveJourneyEntry(changed)
        XCTAssertEqual(state.entries?.first, changed)
        var incoming = original; incoming.originalText = "Synthetic alternative with unresolved quantities"
        state.stageImportedEntries([incoming])
        XCTAssertTrue(state.keepSavedRecord(for: ImportSourceVariant(incoming), keep: true))
        state.saveJourneyEntry(changed)
        XCTAssertEqual(state.entries?.first, changed)
        XCTAssertTrue(state.entries![0].liftingOccurrences![0].quantitiesAreConfirmed)
        XCTAssertEqual(state.reviewedFamiliarExerciseNames(now: now), ["Seated row"])
        var new = changed; new.id = UUID(); new.text = "Synthetic new record"
        XCTAssertFalse(state.liftingReviewNeedsReconfirmation(new))
    }
}
