import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var store: WorkoutStore
    @State private var exerciseName = ""
    @State private var finishConfirmation = false
    @State private var finishingWorkoutID: UUID?
    @State private var reviewDraft: JourneyEntry?
    @FocusState private var keyboardFocused: Bool
    var body: some View {
        NavigationStack {
            Group {
                if let workout = store.state.active {
                    List {
                        Section {
                            Label("Changes save automatically", systemImage: "checkmark.shield")
                            Text("Setting a completed set to 0 reps undoes its completion. Mark it complete again after correcting the reps.").font(.caption)
                            TimelineView(.periodic(from: .now, by: 1)) { context in
                                let remaining = max(0, Int((store.state.restUntil ?? context.date).timeIntervalSince(context.date).rounded(.up)))
                                if remaining > 0, let deadline = store.state.restUntil {
                                    HStack { Text("Rest: \(remaining)s").monospacedDigit(); Spacer(); Button("Skip") { store.update { $0.skipRest(workoutID: workout.id, deadline: deadline) } } }
                                }
                            }
                        }
                        ForEach(workout.exercises) { exercise in
                            Section {
                                if let previous = store.state.previousPerformance(for: exercise.name) {
                                    Text("Previous logged sets: " + previous.sets.map { "\($0.reps) × \($0.weight.formatted()) lb" }.joined(separator: ", "))
                                        .font(.footnote).foregroundStyle(.secondary)
                                    if let completedAt = previous.sets.compactMap(\.completedAt).max() {
                                        Text("Latest set completed: \(completedAt.formatted(date: .abbreviated, time: .shortened))")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                    Text("Reference history, not a suggested load.").font(.caption).foregroundStyle(.secondary)
                                } else { Text("No previous logged performance").font(.footnote).foregroundStyle(.secondary) }
                                let reviewed = store.state.reviewedLiftingEvidence(for: exercise.name)
                                if !reviewed.isEmpty {
                                    DisclosureGroup("Confirmed history notes • separate from workout logs") {
                                        ForEach(reviewed) { entry in
                                            Button("Review full record") {
                                                keyboardFocused = false
                                                reviewDraft = store.state.fullReviewRecord(for: entry)
                                            }.buttonStyle(.borderless)
                                            ForEach(entry.liftingOccurrences ?? []) { row in
                                                VStack(alignment: .leading) {
                                                    Text("Workout day: \(row.day)")
                                                    ForEach(row.reviewedSets ?? []) { set in
                                                        Text("\(set.repsText ?? "") × \(set.loadText ?? "") \(set.unit ?? "")")
                                                    }
                                                    Text("Source: \(entry.source)").font(.caption)
                                                    Text("Record: \(entry.text)").font(.caption)
                                                }
                                            }
                                        }
                                        Text("Latest confirmed workout day only. Records are shown separately and may overlap. Original units are retained; these are reference notes, not suggested loads. Use Review full record to correct or revoke them.").font(.caption)
                                    }.font(.footnote)
                                }
                                ForEach(Array(exercise.sets.enumerated()), id: \.element.id) { si, set in
                                    HStack {
                                        Text("\(si + 1)").foregroundStyle(.secondary)
                                        LiveSetField(title: "Reps", value: Double(set.reps), maximum: 999, integerOnly: true) { value in
                                            store.update { $0.editActiveSet(exerciseID: exercise.id, setID: set.id, reps: value) }
                                        }.focused($keyboardFocused).disabled(exercise.remainingSetsSkipped == true && set.completedAt == nil)
                                        Text("×")
                                        LiveSetField(title: "Weight in pounds", value: set.weight, maximum: 9999, integerOnly: false) { value in
                                            store.update { $0.editActiveSet(exerciseID: exercise.id, setID: set.id, weight: value) }
                                        }.focused($keyboardFocused).disabled(exercise.remainingSetsSkipped == true && set.completedAt == nil)
                                        Text("lb").font(.caption)
                                        Button {
                                            store.update { state in
                                                state.setActiveSetCompletion(exerciseID: exercise.id, setID: set.id,
                                                                             completed: set.completedAt == nil)
                                            }
                                        } label: { Image(systemName: set.completedAt == nil ? "circle" : "checkmark.circle.fill").font(.title2) }
                                        .disabled(set.completedAt == nil && (set.reps < 1 || exercise.remainingSetsSkipped == true))
                                        .accessibilityLabel(set.completedAt == nil ? "Complete set" : "Undo set")
                                    }.buttonStyle(.borderless)
                                }
                                Button(exercise.remainingSetsSkipped == true ? "Restore remaining sets" : "Skip remaining sets") {
                                    store.update { $0.setRemainingSetsSkipped(exerciseID: exercise.id, skipped: exercise.remainingSetsSkipped != true) }
                                }
                                if exercise.remainingSetsSkipped == true {
                                    Text("Remaining sets skipped. Completed sets and the authored plan are retained.").font(.caption)
                                }
                                Button("Add set") { store.update { $0.addActiveSet(workoutID: workout.id, exerciseID: exercise.id) } }
                                    .disabled(exercise.remainingSetsSkipped == true)
                                Menu("Substitute exercise") {
                                    ForEach(["Leg press", "Goblet squat", "Dumbbell bench press", "Seated row", "Lat pulldown", "Leg curl", "Leg extension"].filter { $0 != exercise.name }, id: \.self) { name in
                                        Button(name) { store.update { $0.substituteActiveExercise(exerciseID: exercise.id, with: name) } }
                                    }
                                }.disabled(exercise.remainingSetsSkipped == true || exercise.sets.contains { $0.completedAt != nil })
                                Text("Substitution is available before completing sets for this exercise.").font(.caption).foregroundStyle(.secondary)
                            } header: { Text(exercise.name) }
                        }
                        Section("Add an exercise") {
                            TextField("Exercise name", text: $exerciseName)
                            Button("Add exercise") {
                                var added = false
                                store.update { added = $0.addActiveExercise(workoutID: workout.id, name: exerciseName) }
                                if added && store.error == nil { exerciseName = "" }
                            }.disabled(exerciseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        Button("Finish workout") {
                            finishingWorkoutID = workout.id
                            finishConfirmation = true
                        }
                    }.scrollDismissesKeyboard(.interactively)
                } else { ContentUnavailableView("Ready when you are", systemImage: "dumbbell", description: Text("Start a session from Today.")) }
            }.navigationTitle("Workout")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { keyboardFocused = false }
                }
            }
            .sheet(item: $reviewDraft) { entry in
                EntryEditor(entry: entry) { updated, decisions in
                    store.update { state in
                        state.saveJourneyEntry(updated)
                        for (variant, keep) in decisions { state.keepSavedRecord(for: variant, keep: keep) }
                    }
                    if store.loaded && store.error == nil { reviewDraft = nil }
                } remove: {
                    store.update { $0.deleteJourneyEntry(entry) }
                    if store.loaded && store.error == nil { reviewDraft = nil }
                }
            }
            .confirmationDialog("Save this workout to Journey?", isPresented: $finishConfirmation, titleVisibility: .visible) {
                Button("Finish and save") {
                    if let id = finishingWorkoutID { store.update { $0.finishWorkout(workoutID: id) } }
                }
                Button("Keep training", role: .cancel) {}
            }
        }
    }
}

// String-backed input persists each valid edit without waiting for focus to leave.
private struct LiveSetField: View {
    let title: String
    let value: Double
    let maximum: Double
    let integerOnly: Bool
    let save: (Double) -> Void
    @State private var draft = ""
    @State private var invalid = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            TextField(title, text: $draft)
                .keyboardType(integerOnly ? .numberPad : .decimalPad)
                .accessibilityLabel(title)
                .onAppear { draft = display(value) }
                .onChange(of: draft) { _, text in
                    guard let number = SetInput.parse(text, maximum: maximum, integerOnly: integerOnly,
                                                     decimalSeparator: Locale.current.decimalSeparator ?? ".") else {
                        invalid = true
                        return
                    }
                    invalid = false
                    if number != value { save(number) }
                }
                .onChange(of: value) { _, newValue in
                    // Preserve partial decimal input such as "60." during typing.
                    let normalized = draft.replacingOccurrences(of: Locale.current.decimalSeparator ?? ".", with: ".")
                    if Double(normalized) != Optional(newValue) {
                        draft = display(newValue)
                    }
                }
            if invalid {
                Text("Enter 0–\(Int(maximum))\(integerOnly ? " whole reps" : " lb"). Not saved.")
                    .font(.caption2).foregroundStyle(.red)
            }
        }
    }

    private func display(_ number: Double) -> String {
        (number.rounded() == number ? String(Int(number)) : String(number))
            .replacingOccurrences(of: ".", with: Locale.current.decimalSeparator ?? ".")
    }
}
