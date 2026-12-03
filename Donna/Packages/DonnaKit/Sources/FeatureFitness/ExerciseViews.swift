import SwiftUI
import DonnaCore
import DesignSystem

// MARK: - Uebungen

struct ExerciseLibraryView: View {
    let store: FitnessStore
    @State private var search = ""
    @State private var showNew = false

    var body: some View {
        List {
            Section {
                Button { showNew = true } label: { Label("Neue Übung anlegen", systemImage: "plus") }
            } footer: {
                Text("Eigene Übungen werden gespeichert und zählen für die Muskelkarte und die Erholung mit.")
            }
            ExerciseRows(exercises: filtered, onSelect: nil, onDelete: store.deleteCustomExercise)
        }
        .searchable(text: $search, prompt: "Übung oder Muskel suchen")
        .sheet(isPresented: $showNew) {
            NavigationStack { NewExerciseView(store: store) { _ in showNew = false } }
        }
    }

    private var filtered: [Exercise] { ExerciseFilter.apply(search, to: store.data.allExercises) }
}

enum ExerciseFilter {
    static func apply(_ query: String, to exercises: [Exercise]) -> [Exercise] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return exercises }
        return exercises.filter { ex in
            ex.name.lowercased().contains(q) || ex.muscles.contains { $0.title.lowercased().contains(q) }
        }
    }
}

/// Liste nach Hauptmuskel gruppiert.
struct ExerciseRows: View {
    let exercises: [Exercise]
    let onSelect: ((Exercise) -> Void)?
    let onDelete: ((String) -> Void)?

    var body: some View {
        ForEach(MuscleGroup.allCases) { muscle in
            let group = exercises.filter { $0.primary.first == muscle }
            if !group.isEmpty {
                Section(muscle.title) {
                    ForEach(group) { exercise in
                        row(exercise)
                            .swipeActions {
                                if exercise.isCustom, let onDelete {
                                    Button("Löschen", role: .destructive) { onDelete(exercise.id) }
                                }
                            }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ exercise: Exercise) -> some View {
        let content = VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(exercise.name)
                if exercise.isCustom {
                    Text("eigene").font(.caption2.weight(.semibold)).foregroundStyle(.tint)
                }
            }
            Text(muscleText(exercise)).font(.caption).foregroundStyle(.secondary)
        }
        if let onSelect {
            Button { onSelect(exercise) } label: { content.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle()) }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private func muscleText(_ exercise: Exercise) -> String {
        let main = exercise.primary.map(\.title).joined(separator: ", ")
        let help = exercise.secondary.map(\.title).joined(separator: ", ")
        return help.isEmpty ? main : "\(main) · hilft: \(help)"
    }
}

struct ExercisePickerView: View {
    let store: FitnessStore
    let onPick: (Exercise) -> Void
    @State private var search = ""
    @State private var showNew = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section {
                Button { showNew = true } label: { Label("Neue Übung anlegen", systemImage: "plus") }
            }
            ExerciseRows(exercises: ExerciseFilter.apply(search, to: store.data.allExercises), onSelect: onPick, onDelete: nil)
        }
        .searchable(text: $search, prompt: "Übung oder Muskel suchen")
        .navigationTitle("Übung wählen")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
        }
        .navigationDestination(isPresented: $showNew) {
            NewExerciseView(store: store) { exercise in onPick(exercise) }
        }
    }
}

struct NewExerciseView: View {
    let store: FitnessStore
    let onCreated: (Exercise) -> Void
    @State private var name = ""
    @State private var primary: Set<MuscleGroup> = []
    @State private var secondary: Set<MuscleGroup> = []
    @State private var increment = 2.5

    var body: some View {
        Form {
            Section("Name") {
                TextField("z. B. Kabelzug-Crossover", text: $name)
            }
            Section {
                muscleGrid(selection: $primary, exclude: [])
            } header: {
                Text("Hauptmuskeln")
            } footer: {
                Text("Zählen voll für die Erholung.")
            }
            Section {
                muscleGrid(selection: $secondary, exclude: primary)
            } header: {
                Text("Hilfsmuskeln (optional)")
            } footer: {
                Text("Zählen halb.")
            }
            Section("Gewichtssprung") {
                Stepper("\(Weight.format(increment)) kg pro Steigerung", value: $increment, in: 0.5...10, step: 0.5)
            }
        }
        .navigationTitle("Neue Übung")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Sichern") {
                    let order = MuscleGroup.allCases
                    let exercise = store.addCustomExercise(
                        name: name,
                        primary: order.filter(primary.contains),
                        secondary: order.filter { secondary.contains($0) && !primary.contains($0) },
                        incrementKg: increment
                    )
                    onCreated(exercise)
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || primary.isEmpty)
            }
        }
    }

    private func muscleGrid(selection: Binding<Set<MuscleGroup>>, exclude: Set<MuscleGroup>) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 8)], spacing: 8) {
            ForEach(MuscleGroup.allCases.filter { !exclude.contains($0) }) { muscle in
                let on = selection.wrappedValue.contains(muscle)
                Button {
                    if on { selection.wrappedValue.remove(muscle) } else { selection.wrappedValue.insert(muscle) }
                } label: {
                    Text(muscle.title)
                        .font(.footnote)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(RoundedRectangle(cornerRadius: 10).fill(on ? Color.accentColor.opacity(0.2) : Color(.tertiarySystemFill)))
                        .foregroundStyle(on ? Color.accentColor : Color.primary)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Verlauf

struct HistoryView: View {
    let store: FitnessStore

    var body: some View {
        let sessions = store.data.sessions.sorted { $0.date > $1.date }
        if sessions.isEmpty {
            ScrollView {
                EmptyStateView(
                    systemImage: "clock.arrow.circlepath",
                    accent: .green,
                    title: "Noch kein Training",
                    message: "Starte unter Training einen Trainingstag. Gespeicherte Einheiten erscheinen hier und steuern die Erholung."
                )
                .padding(.top, DS.Spacing.xl)
            }
        } else {
            List {
                ForEach(sessions) { session in
                    NavigationLink {
                        SessionDetailView(store: store, session: session)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.title).font(.headline)
                            Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text(stats(session)).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { offsets in
                    offsets.map { sessions[$0].id }.forEach(store.deleteSession)
                }
            }
        }
    }

    private func stats(_ session: WorkoutSession) -> String {
        let sets = session.logs.flatMap(\.sets)
        let volume = sets.reduce(0) { $0 + $1.volumeKg }
        return "\(session.logs.count) Übungen · \(sets.count) Sätze · \(Weight.format(volume.rounded())) kg bewegt"
    }
}

struct SessionDetailView: View {
    let store: FitnessStore
    let session: WorkoutSession

    var body: some View {
        List {
            Section("Belastung") {
                ForEach(RecoveryCalculator.loads(of: session, exercises: store.exercise), id: \.muscle) { load in
                    HStack {
                        Text(load.muscle.title)
                        Spacer()
                        Text("\(Weight.format(load.hardSets)) harte Sätze · \(Int(load.requiredHours)) h Erholung")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            ForEach(session.logs) { log in
                Section(store.exercise(log.exerciseId)?.name ?? "Unbekannt") {
                    ForEach(log.sets) { set in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(set.reps) × \(Weight.format(set.weightKg)) kg · \(set.rpe.map { "\($0)/10" } ?? "ohne Bewertung")")
                                .monospacedDigit()
                            Text(store.analysis(of: set, exerciseId: log.exerciseId).summary)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(session.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
