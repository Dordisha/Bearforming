import Foundation

public struct LoggedSet: Codable, Identifiable, Equatable {
    public var id = UUID()
    public var reps: Int = 8
    public var weight: Double = 0
    public var completedAt: Date?
    public init() {}
}
public struct Exercise: Codable, Identifiable, Equatable {
    public var id = UUID()
    public var name: String
    public var sets: [LoggedSet]
    /// Skips only remaining work; completed sets remain activity evidence.
    public var remainingSetsSkipped: Bool?
    public func completedSets(now: Date = Date()) -> [LoggedSet] {
        sets.filter { $0.completedAt.map { $0 <= now } ?? false }
    }
    public init(name: String, sets: [LoggedSet] = [LoggedSet(), LoggedSet(), LoggedSet()]) {
        self.name = name; self.sets = sets
    }
}
public struct Workout: Codable, Identifiable, Equatable {
    public var id = UUID()
    public var startedAt = Date()
    public var finishedAt: Date?
    public var splitSlot: String?
    public var exercises: [Exercise]
    public init(exercises: [Exercise]) { self.exercises = exercises }
    public func completedExercises(now: Date = Date()) -> [Exercise] {
        exercises.compactMap { exercise in
            var evidence = exercise
            evidence.sets = exercise.completedSets(now: now)
            return evidence.sets.isEmpty ? nil : evidence
        }
    }
}
public struct CardioTimer: Codable, Equatable, Identifiable {
    public var id = UUID()
    public var startedAt: Date
    public var category: String
    // Optional fields keep timers saved before pause support readable.
    public private(set) var pausedAt: Date?
    public private(set) var pausedSeconds: TimeInterval?
    public private(set) var resumedAt: Date?
    public init(startedAt: Date, category: String) {
        self.startedAt = startedAt; self.category = category
    }
    /// Unpaused clock time, not evidence of moving time or completed exercise.
    public func unpausedSeconds(now: Date) -> TimeInterval? {
        let wall = now.timeIntervalSince(startedAt)
        let excluded = pausedSeconds ?? 0
        let lastResume = resumedAt ?? startedAt
        guard wall.isFinite, wall >= 0, excluded.isFinite, excluded >= 0,
              lastResume >= startedAt, now >= lastResume else { return nil }
        let end = pausedAt ?? now
        guard end >= lastResume, now >= end else { return nil }
        let elapsed = end.timeIntervalSince(startedAt) - excluded
        guard elapsed.isFinite, elapsed >= 0 else { return nil }
        return elapsed
    }
    public mutating func pause(now: Date) {
        guard pausedAt == nil, unpausedSeconds(now: now) != nil else { return }
        pausedAt = now
    }
    public mutating func resume(now: Date) {
        guard let pause = pausedAt, unpausedSeconds(now: now) != nil else { return }
        let excluded = (pausedSeconds ?? 0) + now.timeIntervalSince(pause)
        guard excluded.isFinite else { return }
        pausedSeconds = excluded
        resumedAt = now
        pausedAt = nil
    }
}
public struct FitnessState: Codable, Equatable {
    /// Append only to the session and exercise the user was viewing.
    @discardableResult
    public mutating func addActiveSet(workoutID: UUID, exerciseID: UUID) -> Bool {
        guard active?.id == workoutID,
              let index = active?.exercises.firstIndex(where: { $0.id == exerciseID }),
              active?.exercises[index].remainingSetsSkipped != true else { return false }
        active?.exercises[index].sets.append(LoggedSet())
        return true
    }
    /// Custom movements remain supported; a delayed action cannot edit a new session.
    @discardableResult
    public mutating func addActiveExercise(workoutID: UUID, name: String) -> Bool {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard active?.id == workoutID, !name.isEmpty else { return false }
        active?.exercises.append(Exercise(name: name))
        return true
    }
    /// Validate the whole edit before touching a live set; stale IDs never target a replacement.
    @discardableResult
    public mutating func editActiveSet(exerciseID: UUID, setID: UUID, reps: Double? = nil, weight: Double? = nil) -> Bool {
        guard reps != nil || weight != nil,
              let ei = active?.exercises.firstIndex(where: { $0.id == exerciseID }),
              let exercise = active?.exercises[ei],
              let si = exercise.sets.firstIndex(where: { $0.id == setID }),
              exercise.remainingSetsSkipped != true || exercise.sets[si].completedAt != nil else { return false }
        if let reps { guard reps.isFinite, (0...999).contains(reps), reps.rounded() == reps else { return false } }
        if let weight { guard weight.isFinite, (0...9999).contains(weight) else { return false } }
        if let reps { active?.exercises[ei].sets[si].reps = Int(reps) }
        if let weight { active?.exercises[ei].sets[si].weight = weight }
        // Zero reps cannot remain completed evidence. Match explicit Undo behavior.
        if reps == 0 && exercise.sets[si].completedAt != nil {
            active?.exercises[ei].sets[si].completedAt = nil
            restUntil = nil
        }
        return true
    }
    /// Explicit, idempotent completion intent keyed to the current exercise/set.
    @discardableResult
    public mutating func setActiveSetCompletion(exerciseID: UUID, setID: UUID, completed: Bool, now: Date = Date()) -> Bool {
        guard now.timeIntervalSince1970.isFinite,
              let ei = active?.exercises.firstIndex(where: { $0.id == exerciseID }),
              let exercise = active?.exercises[ei],
              let si = exercise.sets.firstIndex(where: { $0.id == setID }) else { return false }
        let set = exercise.sets[si]
        guard (set.completedAt != nil) != completed else { return false }
        if completed {
            guard exercise.remainingSetsSkipped != true, (1...999).contains(set.reps),
                  set.weight.isFinite, (0...9999).contains(set.weight) else { return false }
            active?.exercises[ei].sets[si].completedAt = now
            restUntil = now.addingTimeInterval(90)
        } else {
            active?.exercises[ei].sets[si].completedAt = nil
            restUntil = nil
        }
        return true
    }
    /// Recheck the current exercise at mutation time, not only when a menu renders.
    @discardableResult
    public mutating func substituteActiveExercise(exerciseID: UUID, with name: String) -> Bool {
        guard let index = active?.exercises.firstIndex(where: { $0.id == exerciseID }),
              let current = active?.exercises[index], current.name != name,
              current.remainingSetsSkipped != true,
              current.sets.allSatisfy({ $0.completedAt == nil }),
              ExerciseCatalog.all.contains(where: { $0.name == name }) else { return false }
        active?.exercises[index] = Exercise(name: name)
        return true
    }
    public mutating func setRemainingSetsSkipped(exerciseID: UUID, skipped: Bool) {
        guard let index = active?.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        active?.exercises[index].remainingSetsSkipped = skipped ? true : nil
    }
    /// An explicit preference, not evidence of completed rest or physical recovery.
    public private(set) var recoverySelectedAt: Date?
    public mutating func chooseRecovery(now: Date = Date()) {
        guard active == nil, activeCardio == nil, recoverySelectedAt == nil,
              now.timeIntervalSince1970.isFinite else { return }
        recoverySelectedAt = now
    }
    public mutating func returnToTraining() { recoverySelectedAt = nil }
    public var activeCardio: CardioTimer?
    public mutating func startCardio(category: String, now: Date = Date()) {
        guard activeCardio == nil, active == nil, recoverySelectedAt == nil, profile?.readiness != "Pain or unwell",
              now.timeIntervalSince1970.isFinite,
              ["Cardio", "Cycling"].contains(category) else { return }
        activeCardio = CardioTimer(startedAt: now, category: category)
    }
    public mutating func pauseCardio(now: Date = Date()) { activeCardio?.pause(now: now) }
    public mutating func resumeCardio(now: Date = Date()) { activeCardio?.resume(now: now) }
    /// Exclude explicit pauses, but still require review of actual exercise time.
    @discardableResult
    public mutating func stopCardio(now: Date = Date()) -> JourneyEntry? {
        guard let timer = activeCardio, let duration = timer.unpausedSeconds(now: now) else { return nil }
        let elapsed = now.timeIntervalSince(timer.startedAt)
        var entry = JourneyEntry()
        entry.id = timer.id
        entry.sourceID = "cardio-timer:" + timer.id.uuidString
        entry.source = "App cardio timer • unpaused clock time, not verified exercise time"
        entry.category = timer.category
        entry.date = timer.startedAt
        entry.text = "Cardio timer stopped. Review the unpaused duration, actual activity and completion status."
        // Whole unpaused minutes, never round a sub-minute timer up to activity.
        if duration >= 60 && duration <= 86400 { entry.durationMinutes = Int(duration / 60) }
        entry.originalText = "Timer started: \(timer.startedAt.timeIntervalSince1970); stopped: \(now.timeIntervalSince1970); elapsed seconds: \(elapsed); paused seconds: \(elapsed - duration); unpaused seconds: \(duration)."
        saveJourneyEntry(entry)
        activeCardio = nil
        return entry
    }
    public mutating func discardCardio() { activeCardio = nil }

    /// Skip only the displayed strength rest interval, never a newer timer/session.
    @discardableResult
    public mutating func skipRest(workoutID: UUID, deadline: Date) -> Bool {
        guard active?.id == workoutID, deadline.timeIntervalSince1970.isFinite,
              restUntil == deadline else { return false }
        restUntil = nil
        return true
    }

    /// A corrected narrative needs a fresh review of any previously entered quantities.
    /// Record dates are deliberately excluded: they are not occurrence/workout dates.
    public func liftingReviewNeedsReconfirmation(_ entry: JourneyEntry) -> Bool {
        guard let saved = (entries ?? []).first(where: { $0.id == entry.id }) else { return false }
        return saved.text != entry.text
    }
    /// Upsert one explicit record without touching strength/session state.
    public mutating func saveJourneyEntry(_ entry: JourneyEntry) {
        var entry = entry
        // Revocation or corrected narrative must not leave dormant quantity approvals.
        if !entry.isEligibleLiftingReview || liftingReviewNeedsReconfirmation(entry) {
            if let rows = entry.liftingOccurrences {
                entry.liftingOccurrences = rows.map { row in
                    var row = row; row.clearQuantityConfirmation(); return row
                }
            }
        }
        var saved = entries ?? []
        if let index = saved.firstIndex(where: { $0.id == entry.id }) {
            saved[index] = entry
        } else {
            saved.append(entry)
        }
        entries = saved
    }
    /// Count performed activity in finished sessions, without using plans or imports.
    public func coachProgressResponse(now: Date = Date()) -> String {
        guard now.timeIntervalSince1970.isFinite else {
            return "Progress is unavailable because the current date is invalid. Your saved log is unchanged."
        }
        var sessions = 0, sets = 0
        for workout in history {
            guard workout.startedAt.timeIntervalSince1970.isFinite,
                  let finished = workout.finishedAt, finished.timeIntervalSince1970.isFinite,
                  finished >= workout.startedAt, finished <= now else { continue }
            let count = workout.completedExercises(now: finished).flatMap(\.sets).filter {
                guard let date = $0.completedAt else { return false }
                return date.timeIntervalSince1970.isFinite && date >= workout.startedAt
            }.count
            if count > 0 { sessions += 1; sets += count }
        }
        return "Your saved workout log contains \(sessions) finished sessions with completed activity and \(sets) completed sets. Planned or skipped work, active sessions and imported notes are not included. This alone does not establish body composition or weight-loss changes."
    }
    /// Explain the current actionable state without replacing an authored workout.
    public func coachTodayResponse(now: Date = Date()) -> String {
        if profile?.readiness == "Pain or unwell" {
            return "Pause training while you feel pain or unwell. This app cannot assess symptoms. Your saved workout is preserved."
        }
        if recoverySelectedAt != nil {
            return "Rest / recovery is selected. Your saved workout and next strength slot are preserved. Choose Return to training in Today when you want to resume; this choice does not measure recovery or record activity."
        }
        if activeCardio != nil {
            return "You have a cardio session in progress. Open Today to resume, stop and review, or discard it. Your saved strength workout is preserved; the running timer is not confirmed completed activity."
        }
        if active != nil {
            return "You have a strength workout in progress. Open Workout to continue your saved session. Planned exercises are not completed activity."
        }
        if let draft = plannedExercises {
            let names = draft.map(\.name).joined(separator: ", ")
            let summary = SessionPreviewSummary(state: self, now: now)
            return (draft.isEmpty ? "Your saved workout is empty." : "Your saved workout: " + names)
                + "\n\(summary.exerciseCount) exercises · \(summary.setCount) planned sets. "
                + summary.explanation + "\nOpen Today to review or edit this workout."
        }
        let plan = TrainingPlan(state: self, now: now)
        return "Unsaved suggestion: " + plan.names.joined(separator: ", ") + "\n" + plan.explanation
            + "\nOpen Today to prepare and review a saved workout."
    }
    /// Full review records behind cycling context, newest first; never synthesized rides.
    public func recentCyclingEvidence(now: Date = Date()) -> [JourneyEntry] {
        (entries ?? []).filter { $0.isRecentCompletedCycling(now: now) }.sorted {
            if $0.date != $1.date { return $0.date > $1.date }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    /// Day-scoped review evidence supports familiarity only, never recovery or loads.
    /// Set membership prevents repeated sources/rows from multiplying influence.
    public func reviewedFamiliarExerciseNames(now: Date = Date()) -> Set<String> {
        var names = Set<String>()
        for entry in entries ?? [] where entry.isEligibleLiftingReview {
            for occurrence in entry.liftingOccurrences ?? [] {
                guard occurrence.useForFamiliarity == true, occurrence.quantitiesAreConfirmed,
                      occurrence.canConfirmQuantities(now: now), let name = occurrence.catalogExerciseName else { continue }
                names.insert(name)
            }
        }
        return names
    }
    /// Read-only confirmed review evidence; never merged into live logs or load targets.
    /// Show all records on the latest explicit workout day rather than guessing
    /// an ordering between messages or combining potentially overlapping sets.
    public func reviewedLiftingEvidence(for name: String, now: Date = Date()) -> [JourneyEntry] {
        var candidates: [JourneyEntry] = []
        for var entry in entries ?? [] where entry.isEligibleLiftingReview {
            let rows = (entry.liftingOccurrences ?? []).filter {
                $0.catalogExerciseName == name && $0.quantitiesAreConfirmed && $0.canConfirmQuantities(now: now)
            }
            if !rows.isEmpty { entry.liftingOccurrences = rows; candidates.append(entry) }
        }
        guard let latest = candidates.flatMap({ $0.liftingOccurrences ?? [] }).map(\.day).max() else { return [] }
        return candidates.compactMap { entry in
            var copy = entry
            copy.liftingOccurrences = entry.liftingOccurrences?.filter { $0.day == latest }
            return copy.liftingOccurrences?.isEmpty == false ? copy : nil
        }.sorted { $0.id.uuidString < $1.id.uuidString }
    }
    /// Resolve a filtered evidence display back to its full saved review record.
    /// Never save the display projection: it can omit other days and movements.
    public func fullReviewRecord(for evidence: JourneyEntry) -> JourneyEntry? {
        (entries ?? []).first { $0.id == evidence.id && $0.sourceID == evidence.sourceID }
    }
    public var plannedExercises: [Exercise]?
    /// Applies to the next draft only; nil preserves the usual profile focus.
    public var sessionFocus: String?
    /// nil disables the opt-in rolling sequence. Time passing never advances it.
    public var nextSplitFocus: String?
    public mutating func configureSplit(startingWith focus: String?, now: Date = Date()) {
        guard active == nil, focus == nil || ["Upper", "Lower"].contains(focus!) else { return }
        nextSplitFocus = focus
        sessionFocus = nil
        refreshPreview(now: now)
    }
    public var planningProfile: TrainingProfile {
        var value = profile ?? TrainingProfile()
        if let next = nextSplitFocus, ["Upper", "Lower"].contains(next) { value.focus = next }
        if let focus = sessionFocus, TrainingProfile.strengthFocuses.contains(focus) {
            value.focus = focus
        }
        return value
    }
    /// Explicit replacement operation. UI confirms before invoking this on an edited draft.
    public mutating func changeSessionFocus(_ focus: String?, now: Date = Date()) {
        guard active == nil, focus == nil || TrainingProfile.strengthFocuses.contains(focus!) else { return }
        sessionFocus = focus
        refreshPreview(now: now)
    }
    public var entries: [JourneyEntry]?
    /// Alternative raw sources only; never activity or planning evidence.
    public var importSourceVariants: [ImportSourceVariant]?
    /// Review navigation only; unresolved alternatives are never activity evidence.
    public var sourceIDsNeedingComparison: Set<String> {
        let savedIDs = Set((entries ?? []).map(\.sourceID))
        return Set((importSourceVariants ?? []).filter {
            $0.keptSavedRecord != true && savedIDs.contains($0.sourceID)
        }.map(\.sourceID))
    }
    public var profile: TrainingProfile?
    public var schemaVersion = 1
    public var active: Workout?
    public var history: [Workout] = []
    public var restUntil: Date?
    public init() {}
    /// Merge review candidates without replacing the owner's edits or approval.
    @discardableResult
    public mutating func stageImportedEntries(_ incoming: [JourneyEntry]) -> ImportSummary {
        var saved = entries ?? []
        // Keep the first saved record even if a legacy state contains repeated IDs.
        var known = [String: JourneyEntry]()
        for entry in saved where known[entry.sourceID] == nil { known[entry.sourceID] = entry }
        // Index raw evidence once per batch; review decisions are not source identity.
        var knownVariants = Set((importSourceVariants ?? []).map(\.sourceIdentity))
        var summary = ImportSummary()
        for var entry in incoming {
            guard !entry.sourceID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                summary.invalid += 1; continue
            }
            if let existing = known[entry.sourceID] {
                summary.duplicates += 1
                // Compare source evidence only, never the owner's editable review.
                if existing.originalText != entry.originalText
                    || existing.originalTimestamp != entry.originalTimestamp
                    || existing.originalRole != entry.originalRole
                    || existing.originalParentSourceID != entry.originalParentSourceID {
                    summary.changedDuplicates += 1
                    let variant = ImportSourceVariant(entry)
                    if knownVariants.insert(variant.sourceIdentity).inserted {
                        if importSourceVariants == nil { importSourceVariants = [] }
                        importSourceVariants?.append(variant)
                    }
                }
                continue
            }
            entry.approved = false
            known[entry.sourceID] = entry
            saved.append(entry)
            summary.added += 1
        }
        if summary.added > 0 { entries = saved }
        return summary
    }
    /// A comparison decision only; never applies alternative evidence to the record.
    @discardableResult
    public mutating func keepSavedRecord(for variant: ImportSourceVariant, keep: Bool) -> Bool {
        guard (entries ?? []).contains(where: { $0.sourceID == variant.sourceID }),
              let index = importSourceVariants?.firstIndex(where: { $0.hasSameSource(as: variant) }) else { return false }
        importSourceVariants?[index].keptSavedRecord = keep ? true : nil
        return true
    }
    public mutating func deleteJourneyEntry(_ entry: JourneyEntry) {
        entries?.removeAll { $0.id == entry.id }
        if !(entries ?? []).contains(where: { $0.sourceID == entry.sourceID }) {
            importSourceVariants?.removeAll { $0.sourceID == entry.sourceID }
        }
    }
    /// Persist one draft so UI actions address the same exercise IDs that
    /// were displayed. Never replace an edited draft merely by reopening Today.
    public mutating func preparePreviewIfNeeded(now: Date = Date()) {
        guard plannedExercises == nil else { return }
        refreshPreview(now: now)
    }
    public mutating func refreshPreview(now: Date = Date()) {
        plannedExercises = TrainingPlan(state: self, now: now).exercises
    }
    /// The preview is a one-session draft. Consume it in the same saved state
    /// as the new workout so a later session gets a fresh recovery-aware plan.
    public mutating func startWorkout(exercises: [Exercise], now: Date = Date()) {
        guard active == nil, activeCardio == nil, recoverySelectedAt == nil, !exercises.isEmpty,
              profile?.readiness != "Pain or unwell" else { return }
        var workout = Workout(exercises: exercises)
        workout.startedAt = now
        if let next = nextSplitFocus, ["Upper", "Lower"].contains(next), planningProfile.focus == next {
            workout.splitSlot = next
        }
        active = workout
        plannedExercises = nil
        sessionFocus = nil
        restUntil = nil
    }
    /// A confirmation belongs to the displayed session, never a later one.
    @discardableResult
    public mutating func finishWorkout(workoutID: UUID, now: Date = Date()) -> Bool {
        guard active?.id == workoutID else { return false }
        finishWorkout(now: now)
        return true
    }
    public mutating func finishWorkout(now: Date = Date()) {
        guard var workout = active else { return }
        workout.finishedAt = now
        if let slot = workout.splitSlot, nextSplitFocus == slot,
           Self.completesSplit(workout, slot: slot, now: now) {
            nextSplitFocus = slot == "Upper" ? "Lower" : "Upper"
        }
        history.append(workout)
        active = nil
        // Also retire previews left by versions predating startWorkout.
        plannedExercises = nil
        sessionFocus = nil
        restUntil = nil
    }
    /// Only fully logged, matching strength work advances the sequence.
    /// Unknown/opposite movements, empty sets and invalid dates do not qualify.
    private static func completesSplit(_ workout: Workout, slot: String, now: Date) -> Bool {
        guard ["Upper", "Lower"].contains(slot), !workout.exercises.isEmpty else { return false }
        var hasPrimary = false
        for exercise in workout.exercises {
            guard let option = ExerciseCatalog.all.first(where: { $0.name == exercise.name }),
                  !exercise.sets.isEmpty,
                  exercise.sets.allSatisfy({ set in
                      guard let date = set.completedAt else { return false }
                      return date >= workout.startedAt && date <= now
                  }) else { return false }
            if option.group == "Core" { continue }
            let group = option.group == "Lower" ? "Lower" : "Upper"
            guard group == slot else { return false }
            hasPrimary = true
        }
        return hasPrimary
    }
    public func previousPerformance(for name: String, now: Date = Date()) -> Exercise? {
        guard now.timeIntervalSince1970.isFinite else { return nil }
        var latest: Exercise?
        var latestCompletion: Date?
        for exercise in history.flatMap(\.exercises) where exercise.name == name {
            let completed = exercise.sets.filter { set in
                guard let date = set.completedAt, date.timeIntervalSince1970.isFinite,
                      (1...999).contains(set.reps), set.weight.isFinite,
                      (0...9999).contains(set.weight) else { return false }
                return date <= now
            }
            guard let date = completed.compactMap(\.completedAt).max() else { continue }
            if latestCompletion == nil || date > latestCompletion! {
                var evidence = exercise
                evidence.sets = completed
                latest = evidence
                latestCompletion = date
            }
        }
        return latest
    }
}

/// Writes occur synchronously before the UI reports success. Atomic replacement
/// preserves the preceding file when a write fails. Failed reads never create a blank file.
public struct StateRepository {
    public let url: URL
    public init(url: URL) { self.url = url }
    public func load() throws -> FitnessState {
        guard FileManager.default.fileExists(atPath: url.path) else { return FitnessState() }
        let state = try JSONDecoder().decode(FitnessState.self, from: Data(contentsOf: url))
        guard state.schemaVersion == 1 else { throw CocoaError(.coderReadCorrupt) }
        return state
    }
    public func save(_ state: FitnessState) throws {
        let data = try JSONEncoder().encode(state)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}

public struct ImportSourceVariant: Codable, Hashable {
    /// Explicit text-only adoption; original evidence and entered lifting rows survive.
    public func reviewDraft(from entry: JourneyEntry) -> JourneyEntry? {
        guard sourceID == entry.sourceID, role == "user", entry.originalRole == "user",
              let text = text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        var draft = entry
        draft.text = text
        draft.adoptedTextSource = sourceIdentity
        draft.approved = false
        draft.durationMinutes = nil
        draft.cardioEffort = nil
        draft.liftingOccurrences = entry.liftingOccurrences?.map { occurrence in
            var row = occurrence; row.clearQuantityConfirmation(); return row
        }
        return draft
    }
    public internal(set) var keptSavedRecord: Bool?
    public let sourceID: String
    public let text: String?
    public let timestamp: Double?
    public let role: String?
    public let parentSourceID: String?
    var sourceIdentity: ImportSourceVariant {
        var identity = self
        identity.keptSavedRecord = nil
        return identity
    }
    public func hasSameSource(as other: ImportSourceVariant) -> Bool {
        sourceID == other.sourceID && text == other.text && timestamp == other.timestamp
            && role == other.role && parentSourceID == other.parentSourceID
    }
    /// Compare only immutable source evidence, never edited review or workout dates.
    public func differences(from entry: JourneyEntry) -> [String]? {
        guard sourceID == entry.sourceID else { return nil }
        var fields = [String]()
        if text != entry.originalText { fields.append("message text") }
        if timestamp != entry.originalTimestamp { fields.append("message date") }
        if role != entry.originalRole { fields.append("author") }
        if parentSourceID != entry.originalParentSourceID { fields.append("reply link") }
        return fields
    }
    public init(_ entry: JourneyEntry) {
        sourceID = entry.sourceID; text = entry.originalText
        timestamp = entry.originalTimestamp; role = entry.originalRole
        parentSourceID = entry.originalParentSourceID
    }
}

public struct ImportSummary: Equatable {
    public var added = 0
    public var duplicates = 0
    public var invalid = 0
    /// Subset of duplicates whose original source evidence differs; never applied.
    public var changedDuplicates = 0
    public init() {}
    public var message: String {
        let result = "Added \(added) notes for review. Skipped \(duplicates) duplicates and \(invalid) records without message identity. Existing records were preserved."
        guard changedDuplicates > 0 else { return result }
        return result + " Of those duplicates, \(changedDuplicates) had different source text, dates or authorship links. Alternatives are retained under Source in Review record, but not applied. Your original evidence, edits and approvals were kept."
    }
}

/// Raw review input retains unknown values without default reps or zero load.
public struct LiftingSetReview: Codable, Identifiable, Equatable {
    public var id = UUID()
    public var repsText: String?
    public var loadText: String?
    public var unit: String?
    public init() {}
    private func present(_ text: String?) -> String? {
        guard let value = text?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }
    public var reps: Int? {
        guard let text = present(repsText), let value = SetInput.parse(text, maximum: 999, integerOnly: true), value >= 1 else { return nil }
        return Int(value)
    }
    public var load: Double? {
        guard let text = present(loadText) else { return nil }
        return SetInput.parse(text, maximum: 9999, integerOnly: false, decimalSeparator: ",")
    }
    public var isValid: Bool {
        (present(repsText) == nil || reps != nil) && (present(loadText) == nil || load != nil)
            && (unit == nil || ["lb", "kg"].contains(unit!))
    }
    public var isQuantified: Bool { isValid && reps != nil && load != nil && unit != nil }
}
/// Review evidence stays separate from live workout history and progression.
public struct LiftingOccurrence: Codable, Identifiable, Equatable {
    // Reverting an edit must not revive an earlier confirmation. Observers also
    // cover nested set edits made through SwiftUI bindings; decoding preserves
    // the stored snapshot because property observers do not run during init.
    public var id = UUID() { didSet { if id != oldValue { clearQuantityConfirmation() } } }
    public var day = "" { didSet { if day != oldValue { clearQuantityConfirmation() } } } // Explicit YYYY-MM-DD; blank is unresolved.
    public var movement = "" { didSet {
        if movement != oldValue { catalogExerciseName = nil; clearQuantityConfirmation() }
    } }
    /// An explicit review choice, never a fuzzy match inferred from source text.
    public private(set) var catalogExerciseName: String? {
        didSet { if catalogExerciseName != oldValue { clearQuantityConfirmation() } }
    }
    @discardableResult public mutating func matchCatalogExercise(_ name: String?) -> Bool {
        guard name == nil || ExerciseCatalog.all.contains(where: { $0.name == name }) else { return false }
        catalogExerciseName = name
        return true
    }
    public var status = "unclear" { didSet { if status != oldValue { clearQuantityConfirmation() } } }
    public var reviewedSets: [LiftingSetReview]? { didSet { if reviewedSets != oldValue { clearQuantityConfirmation() } } }
    public private(set) var useForFamiliarity: Bool?
    @discardableResult public mutating func setFamiliarityUse(_ enabled: Bool, now: Date = Date()) -> Bool {
        if !enabled { useForFamiliarity = nil; return true }
        guard quantitiesAreConfirmed, canConfirmQuantities(now: now), catalogExerciseName != nil else { return false }
        useForFamiliarity = true
        return true
    }
    private var confirmedQuantities: Data?
    private var quantitySnapshot: Data? {
        var copy = self; copy.confirmedQuantities = nil; copy.useForFamiliarity = nil
        let encoder = JSONEncoder(); encoder.outputFormatting = [.sortedKeys]
        return try? encoder.encode(copy)
    }
    public var quantitiesAreConfirmed: Bool {
        confirmedQuantities != nil && confirmedQuantities == quantitySnapshot
    }
    /// Explain the first unresolved review gate without filling unknown evidence.
    public func quantityConfirmationBlocker(now: Date = Date()) -> String? {
        if movement.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Enter the movement from the source." }
        if let name = catalogExerciseName, !ExerciseCatalog.all.contains(where: { $0.name == name }) {
            return "The catalog match is unavailable. Clear it or choose a verified match."
        }
        if day.isEmpty { return "Workout date is unknown. Leave it unresolved unless the source confirms the day." }
        if status != "completed" { return "Only completed activity can be confirmed. Keep planned, skipped or unclear activity as notes." }
        guard let sets = reviewedSets, !sets.isEmpty else { return "No sets recorded. Add only sets supported by the source." }
        for (index, set) in sets.enumerated() {
            let label = "Set \(index + 1)"
            if !set.isValid { return "\(label): check reps (1–999), load (0–9999) and unit (lb or kg)." }
            if set.reps == nil { return "\(label): reps are unknown. Keep them blank unless verified." }
            if set.load == nil { return "\(label): load is unknown. Zero must be explicitly verified." }
            if set.unit == nil { return "\(label): choose the verified load unit, lb or kg." }
        }
        guard isValid else { return "Check the workout date (YYYY-MM-DD) and remove duplicate set rows." }
        guard now.timeIntervalSince1970.isFinite else { return "Current date is unavailable. Confirmation cannot be checked." }
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian); formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        guard day <= formatter.string(from: now) else { return "The workout date is in the future. It cannot confirm completed activity." }
        return nil
    }
    public func canConfirmQuantities(now: Date = Date()) -> Bool {
        quantityConfirmationBlocker(now: now) == nil
    }
    @discardableResult public mutating func confirmQuantities(now: Date = Date()) -> Bool {
        guard canConfirmQuantities(now: now) else { clearQuantityConfirmation(); return false }
        confirmedQuantities = quantitySnapshot; return quantitiesAreConfirmed
    }
    public mutating func clearQuantityConfirmation() { confirmedQuantities = nil; useForFamiliarity = nil }
    public static let statuses = ["unclear", "planned", "completed", "skipped"]
    public init() {}
    public var isValid: Bool {
        guard !movement.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              Self.statuses.contains(status),
              (reviewedSets ?? []).allSatisfy(\.isValid),
              Set((reviewedSets ?? []).map(\.id)).count == (reviewedSets ?? []).count else { return false }
        if day.isEmpty { return true }
        guard day.count == 10, day.enumerated().allSatisfy({ index, value in
            [4, 7].contains(index) ? value == "-" : value.isASCII && value.isNumber
        }) else { return false }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"; formatter.isLenient = false
        guard let date = formatter.date(from: day) else { return false }
        return formatter.string(from: date) == day
    }
}
public struct JourneyEntry: Codable, Identifiable, Equatable {
    public var liftingOccurrences: [LiftingOccurrence]?
    /// All-or-nothing review edit. Source evidence and other records stay intact.
    public mutating func setLiftingOccurrences(_ values: [LiftingOccurrence]) -> Bool {
        guard values.allSatisfy(\.isValid), Set(values.map(\.id)).count == values.count else { return false }
        liftingOccurrences = values.isEmpty ? nil : values
        return true
    }
    public var durationMinutes: Int?
    public var cardioEffort: String?
    public static let cardioEfforts = ["Unknown", "Easy", "Moderate", "Hard"]
    public var isCardio: Bool { category == "Cycling" || category == "Cardio" }
    /// Reviewed owner/manual evidence only; imported assistant advice is not a ride.
    public func isRecentCompletedCycling(now: Date = Date()) -> Bool {
        let age = now.timeIntervalSince(date)
        return category == "Cycling" && approved && status == "completed"
            && (originalRole == nil || originalRole == "user")
            && age.isFinite && age >= 0 && age < 172800
    }
    /// Explicit user input only. Empty duration and unknown effort stay unknown.
    /// Never infer completion, review, duration or effort from free text.
    public mutating func setCardioDetails(duration: String, effort: String) -> Bool {
        guard isCardio else { durationMinutes = nil; cardioEffort = nil; return true }
        let trimmed = duration.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Self.cardioEfforts.contains(effort) else { return false }
        var minutes: Int?
        if !trimmed.isEmpty {
            guard trimmed.allSatisfy({ $0.isASCII && $0.isNumber }),
                  let parsed = Int(trimmed), (1...1440).contains(parsed) else { return false }
            minutes = parsed
        }
        durationMinutes = minutes
        cardioEffort = effort == "Unknown" ? nil : effort
        return true
    }

    public var id = UUID()
    public var date = Date()
    public var category = "Milestone"
    public var text = ""
    public var source = "Manual entry"
    public var sourceID = UUID().uuidString
    public var isEligibleLiftingReview: Bool {
        approved && status == "completed" && ["Lifting", "Imported conversation"].contains(category)
            && (originalRole == nil || originalRole == "user")
    }
    public var originalText: String?
    /// Last explicitly selected text source, not completion or quantity evidence.
    public internal(set) var adoptedTextSource: ImportSourceVariant?
    public var originalTimestamp: Double?
    public var originalRole: String?
    public var originalParentSourceID: String?
    public var status = "unclear"
    public var approved = false
    public init() {}
}
public struct TrainingProfile: Codable, Equatable {
    public static let strengthFocuses = ["Full body", "Upper", "Lower", "Push", "Pull"]
    public var focus: String?
    public var targetCount: Int?
    public var warmedUp: Bool?
    public var returning: Bool?
    public var minutes = 40
    public var equipment = "Gym"
    public var goal = "Build consistency"
    public var readiness = "Ready"
    public init() {}
}
public struct ExerciseOption: Identifiable {
    public var id: String { name }
    public let name: String
    public let group: String
    public let equipment: String
}
public enum ExerciseCatalog {
    public static let all: [ExerciseOption] = [
        .init(name: "Leg press", group: "Lower", equipment: "Gym"),
        .init(name: "Dumbbell bench press", group: "Push", equipment: "Dumbbells"),
        .init(name: "Seated row", group: "Pull", equipment: "Gym"),
        .init(name: "Leg curl", group: "Lower", equipment: "Gym"),
        .init(name: "Lateral raise", group: "Push", equipment: "Dumbbells"),
        .init(name: "Dumbbell curl", group: "Pull", equipment: "Dumbbells"),
        .init(name: "Dead bug", group: "Core", equipment: "Bodyweight"),
        .init(name: "Lat pulldown", group: "Pull", equipment: "Gym"),
        .init(name: "Rope triceps pushdown", group: "Push", equipment: "Gym"),
        .init(name: "Leg extension", group: "Lower", equipment: "Gym"),
        .init(name: "Dumbbell shoulder press", group: "Push", equipment: "Dumbbells"),
        .init(name: "Goblet squat", group: "Lower", equipment: "Dumbbells"),
        .init(name: "Dumbbell row", group: "Pull", equipment: "Dumbbells"),
        .init(name: "Dumbbell floor press", group: "Push", equipment: "Dumbbells"),
        .init(name: "Glute bridge", group: "Lower", equipment: "Bodyweight"),
        .init(name: "Bodyweight squat", group: "Lower", equipment: "Bodyweight"),
        .init(name: "Wall push-up", group: "Push", equipment: "Bodyweight"),
        .init(name: "Bird dog", group: "Core", equipment: "Bodyweight"),
        .init(name: "Standing calf raise", group: "Lower", equipment: "Bodyweight")
    ]
    public static func choices(_ profile: TrainingProfile) -> [ExerciseOption] {
        all.filter { item in
            let equipment = profile.equipment == "Gym" || item.equipment == "Bodyweight" || item.equipment == profile.equipment
            let focus = profile.focus ?? "Full body"
            let matches = focus == "Full body" || item.group == focus || (focus == "Upper" && ["Push", "Pull", "Core"].contains(item.group))
            return equipment && matches
        }
    }
}
/// Advisory only: does not advance a program or rewrite a saved draft.
/// Classify actual sets from the most recently finished session, not its title.
public struct NextFocusSuggestion {
    public let focus: String?
    public let explanation: String
    public init(state: FitnessState, now: Date = Date()) {
        focus = Self.suggestedFocus(state: state, now: now)
        if state.active != nil {
            explanation = "Finish or resume your active workout before choosing the next focus."
        } else if state.profile?.readiness == "Pain or unwell" {
            explanation = "Pause planning while you feel pain or unwell."
        } else if let focus = focus {
            let previous = focus == "Lower" ? "upper-body" : "lower-body"
            explanation = "Your most recently finished session includes logged \(previous) work within 48 hours. Consider \(focus.lowercased()) body next if you feel ready. This is a focus suggestion, not a recovery measurement; your saved workout has not changed."
        } else {
            explanation = "No clear recent upper/lower pattern in your finished workout log. Choose a focus based on how you feel; your saved workout has not changed."
        }
    }
    private static func suggestedFocus(state: FitnessState, now: Date) -> String? {
        guard state.active == nil, state.profile?.readiness != "Pain or unwell" else { return nil }
        let finished = state.history.filter {
            guard let end = $0.finishedAt else { return false }
            return end <= now && end >= $0.startedAt
        }.max { $0.finishedAt! < $1.finishedAt! }
        guard let workout = finished, let end = workout.finishedAt else { return nil }
        var groups = Set<String>()
        for exercise in workout.exercises {
            let logged = exercise.sets.contains { set in
                guard let date = set.completedAt else { return false }
                return date >= workout.startedAt && date <= end
                    && now.timeIntervalSince(date) >= 0 && now.timeIntervalSince(date) < 172800
            }
            guard logged else { continue }
            // Unknown completed movements prevent a confident classification.
            guard let option = ExerciseCatalog.all.first(where: { $0.name == exercise.name }) else { return nil }
            if option.group == "Lower" { groups.insert("Lower") }
            else if ["Push", "Pull"].contains(option.group) { groups.insert("Upper") }
            // Core is neutral and never establishes an upper/lower pattern alone.
        }
        if groups == ["Upper"] { return "Lower" }
        if groups == ["Lower"] { return "Upper" }
        return nil
    }
}

public struct TrainingPlan {
    public var exercises: [Exercise]
    public var names: [String] { exercises.map(\.name) }
    public var explanation: String
    public static func estimate(_ exercises: [Exercise], profile: TrainingProfile) -> Int {
        let seconds = exercises.reduce(0.0) { total, exercise in
            total + exercise.sets.reduce(0.0) { $0 + Double(max(1, $1.reps)) * 4 }
                + Double(max(0, exercise.sets.count - 1)) * 90 + 60
        }
        return Int(ceil(seconds / 60)) + (profile.warmedUp == true ? 0 : 5)
    }
    public init(state: FitnessState, now: Date = Date()) {
        let profile = state.planningProfile
        exercises = []
        if profile.readiness == "Pain or unwell" {
            explanation = "Pause planning while you feel pain or unwell. This app cannot assess symptoms."; return
        }
        // Set completion is the activity evidence; a session may have been opened
        // days earlier. Include saved active sets, but never planned or future sets.
        let logged = state.history + (state.active.map { [$0] } ?? [])
        let completed = logged.flatMap(\.exercises).filter { exercise in
            exercise.sets.contains { set in set.completedAt.map { $0 <= now } ?? false }
        }
        let reviewedFamiliar = state.reviewedFamiliarExerciseNames(now: now)
        let familiar = Set(completed.map(\.name)).union(reviewedFamiliar)
        let trained = Set(completed.filter { exercise in
            exercise.sets.contains { set in
                guard let date = set.completedAt else { return false }
                let age = now.timeIntervalSince(date)
                return age >= 0 && age < 172800
            }
        }.map(\.name))
        let eligible = ExerciseCatalog.choices(profile).filter { !trained.contains($0.name) }
        // Keep the catalog's movement-group sequence; prefer familiar exercises
        // within each group instead of allowing one group's history to dominate.
        var pools: [String: [ExerciseOption]] = [:]
        for group in Set(eligible.map(\.group)) {
            let items = eligible.filter { $0.group == group }
            pools[group] = items.filter { familiar.contains($0.name) }
                + items.filter { !familiar.contains($0.name) }
        }
        let options = eligible.map { item -> ExerciseOption in
            pools[item.group]!.removeFirst()
        }
        let recentCycling = (state.entries ?? []).contains { entry in
            entry.isRecentCompletedCycling(now: now)
        }
        let reduced = profile.readiness == "Low energy" || profile.returning == true
        let target = min(reduced ? 4 : 7, max(1, profile.targetCount ?? (profile.minutes < 35 ? 4 : 6)))
        for option in options {
            let exercise = Exercise(name: option.name, sets: Array(repeating: 0, count: reduced || profile.minutes < 35 ? 2 : 3).map { _ in LoggedSet() })
            if exercises.count < target && Self.estimate(exercises + [exercise], profile: profile) <= profile.minutes {
                exercises.append(exercise)
            }
        }
        explanation = "\(exercises.count) exercises within your \(profile.minutes)-minute budget. Estimates allow 4 seconds per rep, 90-second rests and transitions; actual time varies. Warmup is \(profile.warmedUp == true ? "already completed" : "5 minutes, counted separately")."
        if reduced { explanation += " Reduced sets and accessories for today's feedback." }
        if exercises.contains(where: { familiar.contains($0.name) }) {
            explanation += " Familiar exercises are prioritized within each movement group using completed logged sets or explicitly enabled reviewed history; past weights are not prescribed." }
        if recentCycling {
            explanation += " Your reviewed Journey records include completed cycling within 48 hours. Check today's energy and leg fatigue; ride intensity is not used to automatically change sets or warmup." }
        if !trained.isEmpty { explanation += " Recently logged exercises are excluded; related muscles may still overlap." }
        if exercises.count < target { explanation += " Fewer options fit the equipment, focus, recent log and time budget." }
    }
}
/// A read-only description of the saved draft, never of a newly generated plan.
/// Legacy drafts have no generation metadata, so do not infer their focus or rationale.
public struct SessionPreviewSummary {
    public let exerciseCount: Int
    public let setCount: Int
    public let minutes: Int
    public let explanation: String
    public init(state: FitnessState, now: Date = Date()) {
        let exercises = state.plannedExercises ?? []
        let profile = state.planningProfile
        exerciseCount = exercises.count
        setCount = exercises.reduce(0) { $0 + $1.sets.count }
        minutes = exercises.isEmpty ? 0 : TrainingPlan.estimate(exercises, profile: profile)
        var text = exercises.isEmpty
            ? "No exercises in your saved draft. Add an exercise or reset the suggestion."
            : "This is your saved draft, including any edits. Time is an estimate including warmup; actual time varies. Reset suggestion to rebuild from current preferences and logged activity."
        if profile.readiness == "Pain or unwell" {
            text += " Pause planning while you feel pain or unwell. This app cannot assess symptoms."
        }
        let names = Set(exercises.map(\.name))
        let logged = state.history + (state.active.map { [$0] } ?? [])
        let overlap = logged.flatMap(\.exercises).contains { exercise in
            names.contains(exercise.name) && exercise.sets.contains { set in
                guard let date = set.completedAt else { return false }
                let age = now.timeIntervalSince(date)
                return age >= 0 && age < 172800
            }
        }
        if overlap {
            text += " This draft includes exercises with completed sets logged within 48 hours. Review before starting; your draft has not been changed."
        }
        if (state.entries ?? []).contains(where: { entry in
            entry.isRecentCompletedCycling(now: now)
        }) {
            text += " Your reviewed records include completed cycling within 48 hours. Check your energy and leg fatigue; ride intensity is not used to automatically change this draft or mark warmup complete."
        }
        if !names.isDisjoint(with: state.reviewedFamiliarExerciseNames(now: now)) {
            text += " This draft includes movements you explicitly enabled from reviewed lifting history. That evidence supports familiarity only, not recovery timing or prescribed weights; your draft has not changed."
        }
        explanation = text
    }
}

public enum ChatImport {
    public static let maximumFileBytes = 50_000_000
    public enum FileReadError: Error { case tooLarge, unreadable }

    /// Bound memory before parsing, including files whose size metadata is absent or stale.
    public static func readFile(_ url: URL, maximumBytes: Int = maximumFileBytes) throws -> Data {
        guard maximumBytes >= 0 else { throw FileReadError.tooLarge }
        guard let stream = InputStream(url: url) else { throw FileReadError.unreadable }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 16_384)
        while true {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count >= 0 else { throw stream.streamError ?? FileReadError.unreadable }
            if count == 0 { return data }
            guard count <= maximumBytes - data.count else { throw FileReadError.tooLarge }
            data.append(contentsOf: buffer.prefix(count))
        }
    }
    /// Keep direct owner corrections even when they omit an exercise keyword.
    /// Follow only this message's ancestry; unrelated branches are not evidence.
    private static func isOwnerFollowup(_ text: String) -> Bool {
        let value = normalized(text)
        return ["correction", "actually", "i only", "only", "i did", "i completed", "not that", "to clarify"]
            .contains { value == $0 || value.hasPrefix($0 + " ") }
    }
    private static func hasFitnessAncestor(node: [String: Any], mapping: [String: [String: Any]]) -> Bool {
        var parent = node["parent"] as? String
        var visited = Set<String>()
        while let id = parent, visited.insert(id).inserted, let ancestor = mapping[id] {
            if let message = ancestor["message"] as? [String: Any],
               let content = message["content"] as? [String: Any], let parts = content["parts"] as? [Any],
               matchesFitnessText(parts.compactMap { $0 as? String }.joined(separator: "\n")) { return true }
            parent = ancestor["parent"] as? String
        }
        return false
    }
    private static func normalized(_ text: String) -> String {
        text.lowercased().split { !$0.isLetter && !$0.isNumber }.joined(separator: " ")
    }
    private static func matchesFitnessText(_ text: String) -> Bool {
        let keywords = ["workout", "gym", "squat", "bench", "cycling", "bike", "weight", "deadlift", "reps", "sets", "leg press", "pulldown"]
        // Recognition only: these names do not establish completion, dates,
        // units, or a safe training load. Keep the original message unchanged.
        let variants = ["incline dumbbell press", "incline db press", "shoulder press", "supine press", "lat pull down"]
        let candidate = normalized(text)
        return (keywords + ExerciseCatalog.all.map(\.name) + variants)
            .contains { candidate.contains(normalized($0)) }
    }
    public static func extract(_ data: Data) throws -> [JourneyEntry] {
        guard let conversations = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { throw CocoaError(.coderReadCorrupt) }
        var result: [JourneyEntry] = []
        for conversation in conversations {
            let cid = conversation["id"] as? String ?? conversation["conversation_id"] as? String ?? ""
            guard !cid.isEmpty, let mapping = conversation["mapping"] as? [String: [String: Any]] else { continue }
            for (nodeID, node) in mapping {
                guard let message = node["message"] as? [String: Any], let content = message["content"] as? [String: Any], let parts = content["parts"] as? [Any] else { continue }
                let text = parts.compactMap { $0 as? String }.joined(separator: "\n")
                let role = (message["author"] as? [String: Any])?["role"] as? String ?? "unknown"
                guard matchesFitnessText(text) || (role == "user" && isOwnerFollowup(text) && hasFitnessAncestor(node: node, mapping: mapping)) else { continue }
                var entry = JourneyEntry()
                let mid = message["id"] as? String ?? nodeID
                entry.sourceID = cid + ":" + mid
                entry.category = "Imported conversation"
                entry.text = text
                entry.originalText = text
                entry.originalTimestamp = message["create_time"] as? Double
                entry.date = Date(timeIntervalSince1970: entry.originalTimestamp ?? 0)
                entry.originalRole = role
                if let parent = node["parent"] as? String,
                   let parentMessage = mapping[parent]?["message"] as? [String: Any] {
                    entry.originalParentSourceID = cid + ":" + (parentMessage["id"] as? String ?? parent)
                }
                entry.status = role == "assistant" ? "advice" : "unclear"
                entry.source = "https://chatgpt.com/c/" + cid + " • Message " + mid + " • " + role + " • " + (conversation["title"] as? String ?? "Untitled")
                result.append(entry)
            }
        }
        return result.sorted { $0.date < $1.date }
    }
}

/// Validate an edit before replacing durable set values. No grouping or exponent notation.
public enum SetInput {
    public static func parse(_ text: String, maximum: Double, integerOnly: Bool,
                             decimalSeparator: String = ".") -> Double? {
        let normalized = text.replacingOccurrences(of: decimalSeparator, with: ".")
        guard !normalized.isEmpty,
              normalized.allSatisfy({ "0123456789.".contains($0) }),
              normalized.filter({ $0 == "." }).count <= 1,
              let number = Double(normalized), number.isFinite,
              number >= 0, number <= maximum,
              !integerOnly || number.rounded() == number else { return nil }
        return number
    }
}
