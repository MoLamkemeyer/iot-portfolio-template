import SwiftUI
import DonnaCore
import DesignSystem

// MARK: - Training: Trainingstage oder laufendes Training

struct TrainingTab: View {
    @Bindable var store: FitnessStore
    @State private var editing: WorkoutTemplate?

    var body: some View {
        if store.activeSession != nil {
            ActiveSessionView(store: store)
        } else {
            List {
                Section {
                    ForEach(store.data.templates) { template in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(template.name).font(.headline)
                            Text(summary(of: template)).font(.subheadline).foregroundStyle(.secondary)
                            HStack {
                                Button("Starten") { store.start(template) }
                                    .buttonStyle(.borderedProminent)
                                Button("Bearbeiten") { editing = template }
                                    .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: store.deleteTemplates)
                } header: {
                    Text("Trainingstage")
                } footer: {
                    Text("Hauptübungen sind immer dabei und mit deinen letzten Werten vorausgefüllt. Im Training kannst du alles einzeln löschen oder ergänzen.")
                }

                Section {
                    Button { store.startEmpty() } label: { Label("Freies Training starten", systemImage: "play") }
                    Button {
                        editing = WorkoutTemplate(name: "", items: [])
                    } label: {
                        Label("Neuen Trainingstag anlegen", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $editing) { template in
                NavigationStack {
                    TemplateEditorView(store: store, template: template)
                }
            }
        }
    }

    private func summary(of template: WorkoutTemplate) -> String {
        let main = template.items.filter(\.isMain).compactMap { store.exercise($0.exerciseId)?.name }
        let bonus = template.items.filter { !$0.isMain }.count
        return main.joined(separator: ", ") + (bonus > 0 ? " + \(bonus) Bonus" : "")
    }
}

struct ActiveSessionView: View {
    @Bindable var store: FitnessStore
    @State private var showPicker = false
    @State private var askTemplateName = false
    @State private var templateName = ""
    @State private var confirmDiscard = false

    var body: some View {
        if let binding = Binding($store.activeSession) {
            List {
                Section {
                    TextField("Titel", text: binding.title).font(.headline)
                    Text(binding.wrappedValue.date.formatted(date: .abbreviated, time: .shortened))
                        .foregroundStyle(.secondary)
                }

                ForEach(binding.logs) { $log in
                    ExerciseLogSection(store: store, session: binding.wrappedValue, log: $log) {
                        binding.wrappedValue.logs.removeAll { $0.id == log.id }
                    }
                }

                Section {
                    Button { showPicker = true } label: { Label("Übung hinzufügen", systemImage: "plus.circle") }
                    Button {
                        templateName = binding.wrappedValue.title
                        askTemplateName = true
                    } label: {
                        Label("Als Trainingstag speichern", systemImage: "square.and.arrow.down")
                    }
                }

                Section {
                    Button("Training beenden und speichern") { store.finishActive() }
                        .font(.headline)
                    Button("Training verwerfen", role: .destructive) { confirmDiscard = true }
                } footer: {
                    Text("Bewerte jeden Satz von 1 bis 10. 10 heißt: keine Wiederholung mehr möglich. Ohne Bewertung rechnet Donna mit 7.")
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .sheet(isPresented: $showPicker) {
                NavigationStack {
                    ExercisePickerView(store: store) { exercise in
                        store.addExercise(exercise)
                        showPicker = false
                    }
                }
            }
            .alert("Als Trainingstag speichern", isPresented: $askTemplateName) {
                TextField("Name, z. B. Push", text: $templateName)
                Button("Speichern") {
                    let name = templateName.trimmingCharacters(in: .whitespaces)
                    store.saveAsTemplate(binding.wrappedValue, name: name.isEmpty ? "Mein Training" : name)
                }
                Button("Abbrechen", role: .cancel) {}
            } message: {
                Text("Übungen, Sätze und Wiederholungsbereich werden übernommen.")
            }
            .confirmationDialog("Training verwerfen?", isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button("Verwerfen", role: .destructive) { store.discardActive() }
            }
        }
    }
}

struct ExerciseLogSection: View {
    let store: FitnessStore
    let session: WorkoutSession
    @Binding var log: ExerciseLog
    let onRemove: () -> Void

    var body: some View {
        let exercise = store.exercise(log.exerciseId)
        Section {
            if let suggestion = store.suggestion(for: log, in: session) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ziel: \(suggestion.target)").font(.subheadline.weight(.semibold))
                    Text(suggestion.reason).font(.caption).foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
            }
            ForEach($log.sets) { $set in
                SetRow(
                    number: (log.sets.firstIndex { $0.id == set.id } ?? 0) + 1,
                    set: $set,
                    analysis: store.analysis(of: set, exerciseId: log.exerciseId)
                )
            }
            .onDelete { log.sets.remove(atOffsets: $0) }

            HStack {
                Button {
                    let last = log.sets.last
                    log.sets.append(SetEntry(reps: last?.reps ?? 8, weightKg: last?.weightKg ?? 0))
                } label: {
                    Label("Satz", systemImage: "plus")
                }
                Spacer()
                Toggle("Hauptübung", isOn: $log.isMain).fixedSize()
            }
            .buttonStyle(.borderless)
        } header: {
            HStack {
                VStack(alignment: .leading) {
                    Text(exercise?.name ?? "Unbekannte Übung")
                    if let exercise {
                        Text(exercise.muscles.map(\.title).joined(separator: ", "))
                            .font(.caption2)
                            .textCase(nil)
                    }
                }
                Spacer()
                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("\(exercise?.name ?? "Übung") entfernen")
            }
        }
    }
}

struct SetRow: View {
    let number: Int
    @Binding var set: SetEntry
    let analysis: SetAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: DS.Spacing.s) {
                Text("\(number)").monospacedDigit().foregroundStyle(.secondary).frame(width: 20)
                TextField("Wdh.", value: $set.reps, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 44)
                Text("×").foregroundStyle(.secondary)
                TextField("kg", value: $set.weightKg, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 60)
                Text("kg").foregroundStyle(.secondary)
                Spacer()
                Menu {
                    Picker("Bewertung", selection: $set.rpe) {
                        Text("Keine Bewertung").tag(Int?.none)
                        ForEach((1...10).reversed(), id: \.self) { value in
                            Text("\(value)/10 \(rpeLabel(value))").tag(Int?.some(value))
                        }
                    }
                } label: {
                    Text(set.rpe.map { "\($0)/10" } ?? "?/10")
                        .monospacedDigit()
                        .padding(.horizontal, 10)
                        .frame(minHeight: 32)
                        .background(Capsule().fill(rpeColor.opacity(0.18)))
                        .foregroundStyle(rpeColor)
                }
                .accessibilityLabel("Bewertung")
                .accessibilityValue(set.rpe.map { "\($0) von 10" } ?? "keine")
            }
            if set.reps > 0 {
                Text(analysis.summary).font(.caption).foregroundStyle(.secondary).padding(.leading, 28)
            }
        }
    }

    private var rpeColor: Color {
        switch set.rpe {
        case .none: return .secondary
        case .some(...6): return .green
        case .some(7...8): return .orange
        default: return .red
        }
    }

    private func rpeLabel(_ value: Int) -> String {
        switch value {
        case 10: return "· nichts mehr drin"
        case 9: return "· 1 Wdh. drin"
        case 8: return "· 2 Wdh. drin"
        case 7: return "· 3 Wdh. drin"
        case 5...6: return "· locker bis mittel"
        default: return "· sehr locker"
        }
    }
}

// MARK: - Trainingstag bearbeiten

struct TemplateEditorView: View {
    let store: FitnessStore
    @State var template: WorkoutTemplate
    @State private var showPicker = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section("Name") {
                TextField("z. B. Push, Pull, Beine", text: $template.name)
            }
            Section {
                ForEach($template.items) { $item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(store.exercise(item.exerciseId)?.name ?? "Unbekannt").font(.headline)
                            Spacer()
                            Toggle("Hauptübung", isOn: $item.isMain).labelsHidden()
                        }
                        Text(item.isMain ? "Hauptübung, immer dabei" : "Bonus, wenn Zeit ist")
                            .font(.caption).foregroundStyle(.secondary)
                        Stepper("\(item.targetSets) Sätze", value: $item.targetSets, in: 1...10)
                        Stepper("ab \(item.targetReps.lowerBound) Wdh.", value: lowerBinding($item), in: 1...50)
                        Stepper("bis \(item.targetReps.upperBound) Wdh.", value: upperBinding($item), in: 1...50)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { template.items.remove(atOffsets: $0) }
                .onMove { template.items.move(fromOffsets: $0, toOffset: $1) }

                Button { showPicker = true } label: { Label("Übung hinzufügen", systemImage: "plus") }
            } header: {
                Text("Übungen")
            }
        }
        .navigationTitle(template.name.isEmpty ? "Neuer Trainingstag" : template.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Sichern") {
                    if template.name.trimmingCharacters(in: .whitespaces).isEmpty { template.name = "Mein Training" }
                    store.update(template)
                    dismiss()
                }
                .disabled(template.items.isEmpty)
            }
            ToolbarItem(placement: .topBarLeading) { EditButton() }
        }
        .sheet(isPresented: $showPicker) {
            NavigationStack {
                ExercisePickerView(store: store) { exercise in
                    template.items.append(TemplateItem(exerciseId: exercise.id))
                    showPicker = false
                }
            }
        }
    }

    private func lowerBinding(_ item: Binding<TemplateItem>) -> Binding<Int> {
        Binding(
            get: { item.wrappedValue.targetReps.lowerBound },
            set: { item.wrappedValue.targetReps = $0...max($0, item.wrappedValue.targetReps.upperBound) }
        )
    }

    private func upperBinding(_ item: Binding<TemplateItem>) -> Binding<Int> {
        Binding(
            get: { item.wrappedValue.targetReps.upperBound },
            set: { item.wrappedValue.targetReps = min($0, item.wrappedValue.targetReps.lowerBound)...$0 }
        )
    }
}
