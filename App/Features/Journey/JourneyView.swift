import SwiftUI
import UniformTypeIdentifiers

struct JourneyView: View {
    @EnvironmentObject var store: WorkoutStore
    @State private var importer = false
    @State private var draft: JourneyEntry?
    @State private var importMessage: String?
    @State private var needsSourceComparisonOnly = false
    var body: some View {
        NavigationStack {
            List {
                Section("Your timeline") {
                    Button("Add weight, cardio, ride or milestone") { draft = JourneyEntry() }
                    Button("Import ChatGPT conversation JSON") { importer = true }
                    Text("Select conversations.json or a numbered conversation JSON part, one file at a time (up to 50 MB per file). Extract ZIP files first; ZIP import is not supported. Imports stay pending until reviewed. Original message text is retained; nothing is uploaded.").font(.caption)
                    let pendingSources = store.state.sourceIDsNeedingComparison
                    let visibleEntries = (store.state.entries ?? []).filter {
                        !needsSourceComparisonOnly || pendingSources.contains($0.sourceID)
                    }.sorted { $0.date > $1.date }
                    if !(store.state.importSourceVariants ?? []).isEmpty {
                        Toggle("Needs source comparison only", isOn: $needsSourceComparisonOnly)
                    }
                    if needsSourceComparisonOnly && visibleEntries.isEmpty {
                        Text("No records need source comparison.").font(.caption)
                        Button("Show all records") { needsSourceComparisonOnly = false }
                    }
                    ForEach(visibleEntries) { entry in
                        Button { draft = entry } label: {
                            VStack(alignment: .leading) {
                                Text(entry.category).font(.headline)
                                Text(entry.date, style: .date)
                                Text(entry.text).lineLimit(3)
                                if entry.isCardio {
                                    Text("Duration: \(entry.durationMinutes.map { "\($0) min" } ?? "unknown") · Effort: \(entry.cardioEffort ?? "unknown")").font(.caption)
                                }
                                Text(entry.approved ? "Reviewed • \(entry.status)" : "Needs review • \(entry.status)").font(.caption)
                                if (store.state.importSourceVariants ?? []).contains(where: { $0.sourceID == entry.sourceID }) {
                                    Text(pendingSources.contains(entry.sourceID)
                                         ? "Source comparison needed • alternatives not applied"
                                         : "Source comparison complete • saved record kept").font(.caption)
                                }
                            }
                        }.foregroundStyle(.primary)
                    }
                }
                Section("Logged workouts") {
                    if store.state.history.isEmpty { Text("Finish a workout to start your lifting history.") }
                    ForEach(store.state.history.reversed()) { workout in
                        VStack(alignment: .leading) {
                            Text(workout.startedAt, style: .date).font(.headline)
                            let completed = workout.completedExercises()
                            if completed.isEmpty { Text("No completed sets logged.") }
                            ForEach(completed) { exercise in
                                Text("\(exercise.name): \(exercise.sets.count) completed sets")
                            }
                            DisclosureGroup("Saved plan • \(workout.exercises.count) movements") {
                                ForEach(workout.exercises) { exercise in
                                    Text("\(exercise.name): \(exercise.sets.count) planned sets • \(exercise.completedSets().count) completed\(exercise.remainingSetsSkipped == true ? " • remaining sets skipped" : "")")
                                }
                            }
                        }
                    }
                }
            }.navigationTitle("Journey")
            .fileImporter(isPresented: $importer, allowedContentTypes: [.json]) { result in
                do {
                    let url = try result.get()
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    let data = try ChatImport.readFile(url)
                    let incoming = try ChatImport.extract(data)
                    var summary = ImportSummary()
                    store.update { state in summary = state.stageImportedEntries(incoming) }
                    if store.loaded && store.error == nil {
                        importMessage = incoming.isEmpty
                            ? "No matching fitness messages found. Choose conversations.json or a numbered conversation JSON part from your extracted export."
                            : summary.message
                    }
                } catch ChatImport.FileReadError.tooLarge {
                    importMessage = "Choose a JSON part up to 50 MB (50,000,000 bytes). ZIP import is not supported. Your existing history was preserved."
                } catch { importMessage = "Could not read this export. Your existing history was preserved." }
            }
            .alert("Import", isPresented: Binding(get: { importMessage != nil }, set: { if !$0 { importMessage = nil } })) { Button("OK") { importMessage = nil } } message: { Text(importMessage ?? "") }
            .sheet(item: $draft) { entry in
                EntryEditor(entry: entry) { updated, decisions in
                    store.update { state in
                        state.saveJourneyEntry(updated)
                        for (variant, keep) in decisions { state.keepSavedRecord(for: variant, keep: keep) }
                    }
                    if store.error == nil { draft = nil }
                } remove: {
                    store.update { $0.deleteJourneyEntry(entry) }
                    if store.error == nil { draft = nil }
                }
            }
        }
    }
}

struct EntryEditor: View {
    @EnvironmentObject var store: WorkoutStore
    @State var entry: JourneyEntry
    @State private var durationText: String
    @State private var effort: String
    @State private var liftingOccurrences: [LiftingOccurrence]
    @State private var variantDecisions: [ImportSourceVariant: Bool] = [:]
    init(entry: JourneyEntry, save: @escaping (JourneyEntry, [ImportSourceVariant: Bool]) -> Void, remove: @escaping () -> Void) {
        _entry = State(initialValue: entry)
        _durationText = State(initialValue: entry.durationMinutes.map(String.init) ?? "")
        _effort = State(initialValue: entry.cardioEffort ?? "Unknown")
        _liftingOccurrences = State(initialValue: entry.liftingOccurrences ?? [])
        self.save = save
        self.remove = remove
    }
    private var validatedEntry: JourneyEntry? {
        var copy = entry
        guard copy.setCardioDetails(duration: durationText, effort: effort),
              copy.setLiftingOccurrences(liftingOccurrences) else { return nil }
        return copy
    }
    let save: (JourneyEntry, [ImportSourceVariant: Bool]) -> Void
    let remove: () -> Void
    private var needsLiftingReconfirmation: Bool { store.state.liftingReviewNeedsReconfirmation(entry) }
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                if let error = store.error { Text(error).foregroundStyle(.red) }
                Picker("Type", selection: $entry.category) { ForEach(["Milestone", "Body weight", "Cycling", "Cardio", "Measurement", "Lifting", "Imported conversation"], id: \.self) { Text($0) } }
                DatePicker("Date", selection: $entry.date, displayedComponents: [.date, .hourAndMinute])
                if entry.isCardio {
                    Section("Cardio details • optional") {
                        TextField("Duration in minutes", text: $durationText).keyboardType(.numberPad)
                        Picker("Your effort", selection: $effort) {
                            ForEach(JourneyEntry.cardioEfforts, id: \.self) { Text($0) }
                        }
                        Text("Leave duration blank or effort Unknown if you do not know. These fields describe your record; they do not mark it completed or reviewed.").font(.caption)
                        if validatedEntry == nil {
                            Text("Enter whole minutes from 1 to 1440, or leave blank.").foregroundStyle(.orange)
                        }
                    }
                }
                Section("Record • include original units") { TextEditor(text: $entry.text).frame(minHeight: 140) }
                if ["Lifting", "Imported conversation"].contains(entry.category) || !liftingOccurrences.isEmpty {
                    if needsLiftingReconfirmation {
                        Text("The record text has changed. Save this correction, then reopen to confirm the lifting quantities and enable familiarity again. Entered rows and original evidence are kept.").font(.caption)
                    }
                    LiftingOccurrenceReview(occurrences: $liftingOccurrences, confirmationAllowed: !needsLiftingReconfirmation)
                }
                Section("Source") {
                    if let role = entry.originalRole {
                        Text("Original author: \(role)").font(.caption)
                        Text("The imported date is the message date, not a confirmed workout date. Review each workout day separately; prefer direct owner corrections over assistant recaps. Unknown sets, reps, load and duration remain unresolved; notes do not create completed lifting sets.").font(.caption)
                    }
                    if entry.source != "Manual entry" || entry.originalText != nil || entry.originalRole != nil {
                        if let timestamp = entry.originalTimestamp {
                            Text("Original message date: \(Date(timeIntervalSince1970: timestamp).formatted())").font(.caption)
                        } else { Text("Original message date unknown").font(.caption) }
                        Text("This source date is separate from the editable record date and is not a confirmed workout day.").font(.caption)
                    }
                    if let parent = entry.originalParentSourceID {
                        Text("Reply to: \(parent)").font(.caption).textSelection(.enabled)
                    }
                    if let original = entry.originalText { DisclosureGroup("Original message") { Text(original).textSelection(.enabled) } }
                    if let selected = entry.adoptedTextSource {
                        DisclosureGroup("Selected alternative text source") {
                            Text("Your review was based on this alternative and may include later edits. It does not replace the original message or confirm activity.").font(.caption)
                            Text(selected.text ?? "Text unavailable").textSelection(.enabled)
                            Text("Author: \(selected.role ?? "unknown")").font(.caption)
                            if let timestamp = selected.timestamp, timestamp.isFinite {
                                Text("Message date: \(Date(timeIntervalSince1970: timestamp).formatted())").font(.caption)
                            } else { Text("Message date unknown").font(.caption) }
                            Text("Reply to: \(selected.parentSourceID ?? "unknown")").font(.caption).textSelection(.enabled)
                        }
                    }
                    let variants = (store.state.importSourceVariants ?? []).filter { $0.sourceID == entry.sourceID }
                    if !variants.isEmpty {
                        Text("Alternatives do not influence workouts automatically. Keep the saved record, or explicitly use matching user-authored text in this review draft. Using text clears approval, cardio details and lifting confirmations; original evidence and entered lifting rows remain. Review dates and amounts again. Save commits changes; Cancel discards them.").font(.caption)
                        ForEach(Array(variants.enumerated()), id: \.offset) { index, variant in
                            DisclosureGroup("Alternative source \(index + 1) • not applied") {
                                Toggle("Keep saved record for this alternative", isOn: Binding(
                                    get: { variantDecisions[variant] ?? (variant.keptSavedRecord == true) },
                                    set: { variantDecisions[variant] = $0 }
                                ))
                                Text((variantDecisions[variant] ?? (variant.keptSavedRecord == true)) ? "Decision: keep saved record" : "Needs comparison review").font(.caption)
                                if let differences = variant.differences(from: entry) {
                                    Text(differences.isEmpty ? "Source evidence matches the original" : "Differs from original: " + differences.joined(separator: ", ")).font(.caption)
                                }
                                Text(variant.text ?? "Original text missing").textSelection(.enabled)
                                if variant.reviewDraft(from: entry) != nil {
                                    Button("Use text in review draft") {
                                        if let updated = variant.reviewDraft(from: entry) {
                                            entry = updated
                                            liftingOccurrences = updated.liftingOccurrences ?? []
                                            durationText = ""
                                            effort = "Unknown"
                                            variantDecisions[variant] = false
                                        }
                                    }
                                }
                                Text("Author: \(variant.role ?? "unknown")").font(.caption)
                                if let timestamp = variant.timestamp {
                                    Text("Message date: \(Date(timeIntervalSince1970: timestamp).formatted())").font(.caption)
                                } else { Text("Message date unknown").font(.caption) }
                                Text("Reply to: \(variant.parentSourceID ?? "unknown")").font(.caption).textSelection(.enabled)
                            }
                        }
                    }
                    Text(entry.source).font(.caption).textSelection(.enabled)
                    if entry.source != "Manual entry" && entry.originalTimestamp == nil { Text("Original date missing. Confirm the date before approval.").foregroundStyle(.orange) }
                }
                Picker("Activity status", selection: $entry.status) { ForEach(["unclear", "completed", "planned", "advice"], id: \.self) { Text($0) } }
                Toggle("I reviewed this record", isOn: $entry.approved)
                if !liftingOccurrences.isEmpty && !entry.isEligibleLiftingReview {
                    Text("Saving this record outside reviewed, completed lifting history clears quantity confirmation and familiarity use. Your entered sets and original evidence are kept; confirm and opt in again after reviewing.").font(.caption)
                }
                Text("Reviewed notes can be shown by Coach. Imported free text is not converted to lifting volume or used to choose loads.").font(.caption)
                Button("Delete record", role: .destructive, action: remove)
            }.navigationTitle("Review record")
            .onChange(of: entry.text) { _ in
                for index in liftingOccurrences.indices { liftingOccurrences[index].clearQuantityConfirmation() }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { if let updated = validatedEntry { save(updated, variantDecisions) } }.disabled(validatedEntry == nil || entry.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
            }
        }
    }
}

private struct LiftingOccurrenceReview: View {
    @Binding var occurrences: [LiftingOccurrence]
    let confirmationAllowed: Bool
    var body: some View {
        Section("Lifting occurrences • manual review") {
            Text("Add only what the source supports, one movement and workout day per row. Use direct owner corrections, not assistant recaps. Leave an unknown day blank; the message date is not substituted.").font(.caption)
            ForEach($occurrences) { $occurrence in
                VStack(alignment: .leading) {
                    TextField("Workout day YYYY-MM-DD (optional)", text: $occurrence.day)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    TextField("Movement from source", text: $occurrence.movement)
                    Picker("Catalog exercise", selection: Binding(
                        get: { occurrence.catalogExerciseName ?? "" },
                        set: { occurrence.matchCatalogExercise($0.isEmpty ? nil : $0) }
                    )) {
                        Text("Not matched / unsure").tag("")
                        ForEach(ExerciseCatalog.all) { option in Text(option.name).tag(option.name) }
                    }
                    Text("Match only if this is the same movement. Keep the source wording above; changing it clears the match. Unmatched notes remain reviewable and do not affect progression.").font(.caption)
                    Picker("Occurrence status", selection: $occurrence.status) {
                        ForEach(LiftingOccurrence.statuses, id: \.self) { Text($0) }
                    }
                    LiftingQuantityReview(occurrence: $occurrence, confirmationAllowed: confirmationAllowed)
                    if !occurrence.isValid { Text("Check the movement, workout date and set values. Leave unknown values blank.").foregroundStyle(.orange) }
                    Button("Remove occurrence", role: .destructive) { occurrences.removeAll { $0.id == occurrence.id } }
                }
            }
            Button("Add lifting occurrence") { occurrences.append(LiftingOccurrence()) }
            Text("Saving records your review notes only. It does not create completed sets or overwrite the original message. Review each day separately before marking the record reviewed.").font(.caption)
        }
    }
}

private struct LiftingQuantityReview: View {
    @Binding var occurrence: LiftingOccurrence
    let confirmationAllowed: Bool
    private var sets: Binding<[LiftingSetReview]> {
        Binding(get: { occurrence.reviewedSets ?? [] }, set: { occurrence.reviewedSets = $0.isEmpty ? nil : $0 })
    }
    var body: some View {
        VStack(alignment: .leading) {
            ForEach(sets) { $set in
                HStack {
                    TextField("Reps (unknown if blank)", text: Binding(get: { set.repsText ?? "" }, set: { set.repsText = $0.isEmpty ? nil : $0 }))
                        .keyboardType(.numberPad)
                    TextField("Load (unknown if blank)", text: Binding(get: { set.loadText ?? "" }, set: { set.loadText = $0.isEmpty ? nil : $0 }))
                        .keyboardType(.decimalPad)
                    Picker("Load unit", selection: Binding(get: { set.unit ?? "Unknown" }, set: { set.unit = $0 == "Unknown" ? nil : $0 })) {
                        Text("Unknown").tag("Unknown"); Text("lb").tag("lb"); Text("kg").tag("kg")
                    }
                    Button("Remove set", role: .destructive) { occurrence.reviewedSets?.removeAll { $0.id == set.id } }
                }
            }
            Button("Add set from source") {
                var values = occurrence.reviewedSets ?? []; values.append(LiftingSetReview()); occurrence.reviewedSets = values
            }
            Toggle("I confirm these completed sets and units", isOn: Binding(
                get: { confirmationAllowed && occurrence.quantitiesAreConfirmed },
                set: { value in if value { occurrence.confirmQuantities() } else { occurrence.clearQuantityConfirmation() } }
            )).disabled(!confirmationAllowed || !occurrence.canConfirmQuantities())
            Toggle("Use this movement as familiar", isOn: Binding(
                get: { confirmationAllowed && occurrence.useForFamiliarity == true },
                set: { occurrence.setFamiliarityUse($0) }
            )).disabled(!confirmationAllowed || !occurrence.quantitiesAreConfirmed || occurrence.catalogExerciseName == nil)
            Text("Optional: after this record is reviewed and marked completed, use the matched movement when building a new suggestion. Existing drafts stay unchanged. Imported weights and dates do not set loads or recovery timing. Editing the occurrence clears this choice.").font(.caption)
            if let blocker = occurrence.quantityConfirmationBlocker() {
                Text(blocker).font(.caption).accessibilityLabel("Confirmation unavailable. " + blocker)
            } else if !occurrence.quantitiesAreConfirmed {
                Text("Details are ready for your review. Confirm only what the source supports.").font(.caption)
            }
            Text("Use one row per known set. Blank values stay unknown; enter 1–999 reps and 0–9999 load with lb or kg. Confirmation requires a completed occurrence and a known, nonfuture workout day. Changing details invalidates confirmation. Duration remains unresolved. These review notes do not yet update workout history or progression.").font(.caption)
        }
    }
}
