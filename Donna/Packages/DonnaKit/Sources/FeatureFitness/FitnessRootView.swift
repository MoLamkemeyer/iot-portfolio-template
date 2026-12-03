import SwiftUI
import DonnaCore
import DesignSystem

extension RecoveryStatus {
    var color: Color {
        switch self {
        case .ready: return .green
        case .partial: return .yellow
        case .recovering: return .red
        }
    }
}

/// Interaktive Koerperkarte, Muskeln sind einzeln antippbar.
struct MuscleMapView: View {
    let side: BodySide
    let selection: Set<MuscleGroup>
    let status: (MuscleGroup) -> RecoveryStatus
    let onTap: (MuscleGroup) -> Void

    private let silhouette = [SVGPath.parse(MuscleMapGeometry.silhouette), SVGPath.parse(MuscleMapGeometry.arm)]
    private let head = Path(ellipseIn: CGRect(x: 82, y: 12, width: 36, height: 36))

    var body: some View {
        ZStack {
            CanvasShape(source: head).fill(Color(.systemGray5))
            ForEach([false, true], id: \.self) { mirrored in
                ForEach(silhouette.indices, id: \.self) { index in
                    CanvasShape(source: silhouette[index], mirrored: mirrored).fill(Color(.systemGray5))
                }
                ForEach(MuscleMapGeometry.muscles(for: side)) { spec in
                    muscleShape(spec.muscle, path: SVGPath.parse(spec.d), mirrored: mirrored)
                }
            }
        }
        .aspectRatio(MuscleMapGeometry.canvas, contentMode: .fit)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Muskelkarte \(side.title)")
    }

    private func muscleShape(_ muscle: MuscleGroup, path: Path, mirrored: Bool) -> some View {
        let shape = CanvasShape(source: path, mirrored: mirrored)
        let isSelected = selection.contains(muscle)
        return shape
            .fill(status(muscle).color.opacity(isSelected ? 1 : 0.7))
            .overlay(shape.stroke(isSelected ? Color.primary : Color(.systemBackground), lineWidth: isSelected ? 2 : 1))
            .contentShape(shape)
            .onTapGesture { onTap(muscle) }
            .accessibilityElement()
            .accessibilityLabel(muscle.title)
            .accessibilityValue(status(muscle).title)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            // Nur die linke Haelfte fuer VoiceOver, sonst waere jeder Muskel doppelt.
            .accessibilityHidden(mirrored)
    }
}

public struct FitnessRootView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case body = "Körper", training = "Training", exercises = "Übungen", history = "Verlauf"
        var id: String { rawValue }
    }

    @State private var store = FitnessStore()
    @State private var tab: Tab = .body

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            Picker("Bereich", selection: $tab) {
                ForEach(Tab.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, DS.Spacing.m)
            .padding(.bottom, DS.Spacing.s)

            switch tab {
            case .body: BodyTab(store: store, openTraining: { tab = .training })
            case .training: TrainingTab(store: store)
            case .exercises: ExerciseLibraryView(store: store)
            case .history: HistoryView(store: store)
            }
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(AppModule.fitness.title)
    }
}

// MARK: - Koerper

struct BodyTab: View {
    let store: FitnessStore
    let openTraining: () -> Void
    @State private var side: BodySide = .front
    @State private var selection: [MuscleGroup] = []
    @State private var plan: WorkoutPlan?

    var body: some View {
        ScrollView {
            VStack(spacing: DS.Spacing.m) {
                Picker("Ansicht", selection: $side) {
                    ForEach(BodySide.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, DS.Spacing.m)

                MuscleMapView(side: side, selection: Set(selection), status: store.status, onTap: toggle)
                    .frame(maxHeight: 420)
                    .padding(.horizontal, DS.Spacing.m)

                legend

                if !selection.isEmpty {
                    Button {
                        plan = WorkoutPlanner.plan(for: selection, status: store.status)
                    } label: {
                        Text("Training für \(selection.map(\.title).joined(separator: " und ")) erstellen")
                            .frame(maxWidth: .infinity, minHeight: DS.minTouchTarget)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal, DS.Spacing.m)
                }

                if let plan { planCard(plan) }
                ForEach(selection) { muscleCard($0) }
            }
            .padding(.vertical, DS.Spacing.m)
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func toggle(_ muscle: MuscleGroup) {
        if let index = selection.firstIndex(of: muscle) { selection.remove(at: index) } else { selection.append(muscle) }
        plan = nil
    }

    private var legend: some View {
        HStack(spacing: DS.Spacing.m) {
            ForEach([RecoveryStatus.ready, .partial, .recovering], id: \.self) { status in
                Label { Text(status.title) } icon: { Circle().fill(status.color).frame(width: 10, height: 10) }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func muscleCard(_ muscle: MuscleGroup) -> some View {
        let status = store.status(muscle)
        let recovery = store.recovery[muscle]
        return VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text(muscle.title).font(.headline)
            Group {
                if let recovery, status != .ready {
                    Text("\(status.title) · bereit in ca. \(recovery.hoursLeft()) h (braucht \(Int(recovery.requiredHours)) h)")
                } else if let recovery {
                    Text("Bereit · zuletzt \(recovery.trainedAt.formatted(.relative(presentation: .named)))")
                } else {
                    Text("Bereit · noch kein Training erfasst")
                }
            }
            .font(.subheadline)
            .foregroundStyle(status.color)
            Text("Grunderholung \(Int(muscle.baseRecoveryHours)) h, angepasst an Bewertung, Sätze und Wiederholungen.")
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(store.exercises(primary: muscle)) { exercise in
                Label(exercise.name, systemImage: exercise.isCustom ? "star" : "dumbbell")
            }
        }
        .donnaCard()
        .padding(.horizontal, DS.Spacing.m)
    }

    private func planCard(_ plan: WorkoutPlan) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text("Vorschlag").font(.headline)
            if !plan.stillRecovering.isEmpty {
                Text("\(plan.stillRecovering.map(\.title).joined(separator: ", ")) erholt sich noch. Leichter trainieren oder verschieben.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.orange)
            }
            ForEach(Array(plan.items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline) {
                    Text("\(index + 1).").monospacedDigit().foregroundStyle(.secondary)
                    Text(item.exercise)
                    Spacer()
                    Text(item.muscle.title).font(.caption).foregroundStyle(.secondary)
                }
            }
            Button("Training starten") {
                store.start(plan: plan)
                openTraining()
            }
            .buttonStyle(.bordered)
            .disabled(store.activeSession != nil)
            if store.activeSession != nil {
                Text("Es läuft schon ein Training.").font(.caption).foregroundStyle(.secondary)
            }
        }
        .donnaCard()
        .padding(.horizontal, DS.Spacing.m)
    }
}
