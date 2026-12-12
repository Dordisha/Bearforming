import XCTest
@testable import FitnessCore

final class ImportMergeTests: XCTestCase {
    private func note(_ key: String, text: String = "Seated row") -> JourneyEntry {
        var entry = JourneyEntry()
        entry.sourceID = key; entry.text = text; entry.originalText = text
        entry.originalTimestamp = 1000; entry.date = Date(timeIntervalSince1970: 1000)
        entry.category = "Imported conversation"
        return entry
    }
    func testSequentialExportPartsPreserveSourceDatesAndReviewAcrossPersistence() throws {
        func conversation(_ id: String, _ messageID: String, _ date: Double, _ text: String) -> [String: Any] {
            ["id": id, "title": "Synthetic export part", "mapping": [messageID: ["message": [
                "id": messageID, "create_time": date, "author": ["role": "user"],
                "content": ["parts": [text]]
            ]]]]
        }
        let first = conversation("synthetic-a", "same-message", 1_000, "Workout on 2030-04-10: seated row completed; amounts unknown.")
        let duplicate = conversation("synthetic-a", "same-message", 99_000, "Changed export recap: gym plan.")
        let second = conversation("synthetic-b", "same-message", 90_000, "Workout on 2030-04-11: cycling completed; duration unknown.")
        let firstData = try JSONSerialization.data(withJSONObject: [first])
        let secondData = try JSONSerialization.data(withJSONObject: [duplicate, second])
        let now = Date(timeIntervalSince1970: 2_000_000_000)
        var state = FitnessState(); state.preparePreviewIfNeeded(now: now)
        state.active = Workout(exercises: [Exercise(name: "Leg press")])
        let baseline = state
        XCTAssertEqual(state.stageImportedEntries(try ChatImport.extract(firstData)).added, 1)
        var reviewed = try XCTUnwrap(state.entries?.first)
        reviewed.text = "Synthetic owner review: keep amounts unresolved"
        reviewed.approved = true; reviewed.status = "completed"; reviewed.category = "Lifting"
        reviewed.date = Date(timeIntervalSince1970: 2_000) // Explicit review date differs from original message date.
        state.saveJourneyEntry(reviewed)
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let repository = StateRepository(url: directory.appendingPathComponent("state.json"))
        try repository.save(state); state = try repository.load()
        let summary = state.stageImportedEntries(try ChatImport.extract(secondData))
        XCTAssertEqual(summary.added, 1); XCTAssertEqual(summary.duplicates, 1); XCTAssertEqual(summary.invalid, 0)
        XCTAssertEqual(summary.changedDuplicates, 1)
        try repository.save(state); state = try repository.load()
        XCTAssertEqual(state.entries?.count, 2)
        XCTAssertEqual(state.entries?.first(where: { $0.sourceID == "synthetic-a:same-message" }), reviewed)
        let added = try XCTUnwrap(state.entries?.first(where: { $0.sourceID == "synthetic-b:same-message" }))
        XCTAssertEqual(reviewed.originalTimestamp, 1_000)
        XCTAssertTrue(reviewed.originalText!.contains("2030-04-10"))
        XCTAssertEqual(added.originalTimestamp, 90_000); XCTAssertEqual(added.date, Date(timeIntervalSince1970: 90_000))
        XCTAssertTrue(added.originalText!.contains("2030-04-11"))
        XCTAssertFalse(added.approved); XCTAssertEqual(added.status, "unclear"); XCTAssertNil(added.liftingOccurrences)
        XCTAssertEqual(state.active, baseline.active); XCTAssertEqual(state.history, baseline.history)
        XCTAssertEqual(state.plannedExercises, baseline.plannedExercises)
        XCTAssertEqual(SessionPreviewSummary(state: state, now: now).explanation, SessionPreviewSummary(state: baseline, now: now).explanation)
        let saved = state
        let repeated = state.stageImportedEntries(try ChatImport.extract(secondData))
        XCTAssertEqual(repeated.added, 0); XCTAssertEqual(repeated.duplicates, 2); XCTAssertEqual(state, saved)
        XCTAssertEqual(repeated.changedDuplicates, 1)
    }
    func testRepeatedBatchAddsOnceAndReportsDuplicates() throws {
        var state = FitnessState()
        let entry = note("chat:message")
        let first = state.stageImportedEntries([entry, entry])
        XCTAssertEqual(first.added, 1); XCTAssertEqual(first.duplicates, 1)
        XCTAssertEqual(first.changedDuplicates, 0)
        let saved = state
        let second = state.stageImportedEntries([entry])
        XCTAssertEqual(second.added, 0); XCTAssertEqual(second.duplicates, 1)
        XCTAssertEqual(state, saved)
        let restored = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(restored, saved)
    }
    func testReviewAndOriginalEvidenceSurviveChangedExport() {
        var reviewed = note("chat:message")
        reviewed.text = "Owner corrected date and units"; reviewed.approved = true
        reviewed.status = "completed"; reviewed.category = "Cycling"
        var state = FitnessState(); state.entries = [reviewed]
        let summary = state.stageImportedEntries([note("chat:message", text: "Changed export")])
        XCTAssertEqual(summary.duplicates, 1)
        XCTAssertEqual(summary.changedDuplicates, 1)
        XCTAssertEqual(state.entries, [reviewed])
    }
    func testSourceEvidenceChangesAreReportedWithoutApplyingThem() throws {
        var original = note("synthetic:source")
        original.originalRole = "user"; original.originalParentSourceID = "synthetic:parent"
        original.approved = true; original.status = "completed"
        var variants = [JourneyEntry]()
        var changed = original; changed.originalText = "Synthetic changed workout"; variants.append(changed)
        changed = original; changed.originalTimestamp = 2_000; variants.append(changed)
        changed = original; changed.originalRole = "assistant"; variants.append(changed)
        changed = original; changed.originalParentSourceID = "synthetic:other"; variants.append(changed)
        changed = original; changed.originalTimestamp = nil; variants.append(changed)
        changed = original; changed.originalText = nil; variants.append(changed)
        for candidate in variants {
            var state = FitnessState(); state.entries = [original]; state.preparePreviewIfNeeded()
            let before = state
            let summary = state.stageImportedEntries([candidate])
            XCTAssertEqual(summary.added, 0); XCTAssertEqual(summary.duplicates, 1)
            XCTAssertEqual(summary.changedDuplicates, 1); XCTAssertEqual(summary.invalid, 0)
            XCTAssertTrue(summary.message.contains("but not applied"))
            XCTAssertEqual(state.importSourceVariants, [ImportSourceVariant(candidate)])
            let restored = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
            XCTAssertEqual(restored, state)
            var activity = restored; activity.importSourceVariants = nil
            XCTAssertEqual(activity, before)
        }
    }
    func testOwnerReviewEditsAndExportTitleDoNotCountAsSourceChanges() {
        let incoming = note("synthetic:review")
        var reviewed = incoming
        reviewed.text = "Explicit owner correction"; reviewed.approved = true
        reviewed.status = "completed"; reviewed.category = "Lifting"
        reviewed.date = Date(timeIntervalSince1970: 5_000)
        reviewed.source = "Renamed conversation title"
        var occurrence = LiftingOccurrence(); occurrence.movement = "Seated row"
        reviewed.liftingOccurrences = [occurrence]
        var state = FitnessState(); state.entries = [reviewed]
        let summary = state.stageImportedEntries([incoming])
        XCTAssertEqual(summary.duplicates, 1); XCTAssertEqual(summary.changedDuplicates, 0)
        XCTAssertFalse(summary.message.contains("Incoming differences"))
        XCTAssertEqual(state.entries, [reviewed])
    }
    func testChangedDuplicatesWithinOneBatchAndLegacyRepeatedIDsKeepFirstEvidence() {
        let first = note("synthetic:batch")
        let changed = note("synthetic:batch", text: "Synthetic different gym note")
        var state = FitnessState()
        let summary = state.stageImportedEntries([first, changed, first])
        XCTAssertEqual(summary.added, 1); XCTAssertEqual(summary.duplicates, 2)
        XCTAssertEqual(summary.changedDuplicates, 1); XCTAssertEqual(state.entries, [first])
        // Older persisted duplicate identities must neither crash nor overwrite a record.
        state.entries = [first, changed]
        let before = state
        let repeated = state.stageImportedEntries([first, changed])
        XCTAssertEqual(repeated.added, 0); XCTAssertEqual(repeated.duplicates, 2)
        XCTAssertEqual(repeated.changedDuplicates, 1); XCTAssertEqual(state, before)
    }
    func testNewCandidatesRemainPendingWithoutChangingWorkoutOrPreview() {
        var state = FitnessState(); state.refreshPreview()
        state.active = Workout(exercises: [Exercise(name: "Leg press")])
        let before = state
        var incoming = note("chat:new"); incoming.approved = true
        let summary = state.stageImportedEntries([incoming])
        XCTAssertEqual(summary.added, 1)
        XCTAssertEqual(state.entries?.first?.approved, false)
        XCTAssertEqual(state.entries?.first?.originalText, incoming.originalText)
        XCTAssertEqual(state.entries?.first?.originalTimestamp, incoming.originalTimestamp)
        XCTAssertEqual(state.active, before.active)
        XCTAssertEqual(state.history, before.history)
        XCTAssertEqual(state.plannedExercises, before.plannedExercises)
    }
    func testEmptyAndInvalidBatchesDoNotAlterStateAndIdentityIncludesConversation() {
        var state = FitnessState()
        XCTAssertEqual(state.stageImportedEntries([]), ImportSummary())
        XCTAssertNil(state.entries)
        let invalid = state.stageImportedEntries([note(""), note("  ")])
        XCTAssertEqual(invalid.invalid, 2); XCTAssertNil(state.entries)
        let separate = state.stageImportedEntries([note("chat1:same"), note("chat2:same")])
        XCTAssertEqual(separate.added, 2); XCTAssertEqual(separate.duplicates, 0)
    }
}
