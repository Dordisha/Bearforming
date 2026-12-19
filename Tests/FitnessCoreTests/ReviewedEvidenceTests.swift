import XCTest
@testable import FitnessCore

final class ReviewedEvidenceTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 2_000_000_000)
    func record(_ day: String, unit: String = "kg") -> JourneyEntry {
        var row = LiftingOccurrence(); row.day = day; row.movement = "Synthetic row"; row.status = "completed"
        row.matchCatalogExercise("Seated row")
        var set = LiftingSetReview(); set.repsText = "8"; set.loadText = "20"; set.unit = unit
        row.reviewedSets = [set]; XCTAssertTrue(row.confirmQuantities(now: now))
        var entry = JourneyEntry(); entry.category = "Lifting"; entry.approved = true; entry.status = "completed"
        entry.originalRole = "user"; entry.originalText = "Synthetic evidence"; entry.liftingOccurrences = [row]
        return entry
    }
    func testLatestWorkoutDayIgnoresMessageDatesAndKeepsOverlappingUnitsSeparate() throws {
        var old = record("2030-01-01"); old.originalTimestamp = now.timeIntervalSince1970; old.date = now
        let a = record("2030-01-02", unit: "kg"), b = record("2030-01-02", unit: "lb")
        var state = FitnessState(); state.entries = [old, a, b]; state.preparePreviewIfNeeded(now: now)
        let before = state
        let rows = state.reviewedLiftingEvidence(for: "Seated row", now: now)
        XCTAssertEqual(Set(rows.map(\.id)), Set([a.id, b.id]))
        XCTAssertEqual(Set(rows.flatMap { $0.liftingOccurrences ?? [] }.flatMap { $0.reviewedSets ?? [] }.compactMap(\.unit)), ["kg", "lb"])
        XCTAssertEqual(state, before); XCTAssertNil(state.previousPerformance(for: "Seated row", now: now))
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(state.reviewedLiftingEvidence(for: "Seated row", now: now), rows)
        state.entries?.reverse()
        XCTAssertEqual(state.reviewedLiftingEvidence(for: "Seated row", now: now), rows)
    }
    func testIneligibleUnknownEditedAndUnmatchedEvidenceIsExcluded() {
        let edits: [(inout JourneyEntry) -> Void] = [
            { $0.approved = false }, { $0.status = "planned" }, { $0.originalRole = "assistant" },
            { $0.category = "Cycling" }, { $0.liftingOccurrences![0].day = "" },
            { $0.liftingOccurrences![0].day = "2099-01-01" },
            { $0.liftingOccurrences![0].reviewedSets![0].loadText = nil },
            { $0.liftingOccurrences![0].matchCatalogExercise(nil) },
            { $0.liftingOccurrences![0].status = "skipped" },
            { $0.liftingOccurrences![0].clearQuantityConfirmation() }
        ]
        for edit in edits {
            var entry = record("2030-01-02"); edit(&entry)
            var state = FitnessState(); state.entries = [entry]
            XCTAssertTrue(state.reviewedLiftingEvidence(for: "Seated row", now: now).isEmpty)
        }
        var state = FitnessState(); state.entries = [record("2030-01-02")]
        XCTAssertTrue(state.reviewedLiftingEvidence(for: "Dumbbell row", now: now).isEmpty)
        XCTAssertTrue(state.reviewedLiftingEvidence(for: "Seated row", now: Date(timeIntervalSince1970: .nan)).isEmpty)
    }
    func testRevocationRemovesEvidenceAndAlternativesNeverSupplyIt() {
        var entry = record("2030-01-02")
        var state = FitnessState(); state.saveJourneyEntry(entry)
        XCTAssertEqual(state.reviewedLiftingEvidence(for: "Seated row", now: now).count, 1)
        state.importSourceVariants = [ImportSourceVariant(entry)]
        entry.approved = false; state.saveJourneyEntry(entry)
        XCTAssertTrue(state.reviewedLiftingEvidence(for: "Seated row", now: now).isEmpty)
        var saved = state.entries![0]; saved.approved = true; state.saveJourneyEntry(saved)
        XCTAssertTrue(state.reviewedLiftingEvidence(for: "Seated row", now: now).isEmpty)
        XCTAssertTrue(state.history.isEmpty)
    }
    func testReviewResolvesFullRecordWithoutDroppingHiddenDaysOrMovements() throws {
        var entry = record("2030-01-02")
        var other = record("2030-01-01").liftingOccurrences![0]
        other.matchCatalogExercise("Leg press")
        entry.liftingOccurrences!.append(other)
        var state = FitnessState(); state.saveJourneyEntry(entry)
        state.preparePreviewIfNeeded(now: now); state.active = Workout(exercises: state.plannedExercises ?? [])
        let before = state
        let display = try XCTUnwrap(state.reviewedLiftingEvidence(for: "Seated row", now: now).first)
        XCTAssertEqual(display.liftingOccurrences?.count, 1)
        var full = try XCTUnwrap(state.fullReviewRecord(for: display))
        XCTAssertEqual(full, entry); XCTAssertEqual(state, before)
        full.text = "Synthetic correction"; state.saveJourneyEntry(full)
        XCTAssertEqual(state.entries?.first?.liftingOccurrences?.count, 2)
        XCTAssertEqual(state.active, before.active); XCTAssertEqual(state.plannedExercises, before.plannedExercises)
        XCTAssertEqual(state.history, before.history)
        state = try JSONDecoder().decode(FitnessState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(state.fullReviewRecord(for: display)?.text, "Synthetic correction")
    }
    func testReviewResolutionRejectsDeletedAndMismatchedSourceIdentity() {
        let entry = record("2030-01-02")
        var state = FitnessState(); state.saveJourneyEntry(entry)
        var mismatch = entry; mismatch.sourceID = "different-source"
        XCTAssertNil(state.fullReviewRecord(for: mismatch))
        state.deleteJourneyEntry(entry)
        XCTAssertNil(state.fullReviewRecord(for: entry))
        var replacement = entry; replacement.id = UUID(); state.saveJourneyEntry(replacement)
        XCTAssertNil(state.fullReviewRecord(for: entry))
    }

}
