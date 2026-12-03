import SwiftUI
import Observation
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

/// Merkt sich, wann welcher Muskel zuletzt trainiert wurde.
/// Ab Meilenstein 8 kommen die Daten zusaetzlich aus HealthKit-Workouts.
@Observable
final class FitnessStore {
    private(set) var lastTrained: [MuscleGroup: Date]
    @ObservationIgnored private let defaults: UserDefaults
    private static let key = "donna.fitness.lastTrained"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let raw = defaults.dictionary(forKey: Self.key) as? [String: Double] ?? [:]
        var map: [MuscleGroup: Date] = [:]
        for (key, value) in raw {
            if let muscle = MuscleGroup(rawValue: key) { map[muscle] = Date(timeIntervalSince1970: value) }
        }
        lastTrained = map
    }

    func status(_ muscle: MuscleGroup) -> RecoveryStatus {
        RecoveryStatus.of(lastTrained: lastTrained[muscle])
    }

    func markTrained(_ muscle: MuscleGroup, at date: Date = .now) {
        lastTrained[muscle] = date
        let raw = Dictionary(uniqueKeysWithValues: lastTrained.map { ($0.key.rawValue, $0.value.timeIntervalSince1970) })
        defaults.set(raw, forKey: Self.key)
    }

    func lastTrainedText(_ muscle: MuscleGroup) -> String {
        guard let date = lastTrained[muscle] else { return "noch nicht erfasst" }
        return date.formatted(.relative(presentation: .named))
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
            // Nur die linke Haelfte fuer VoiceOver, sonst waere jeder Muskel doppelt.
            .accessibilityHidden(mirrored)
            .accessibilityElement()
            .accessibilityLabel(muscle.title)
            .accessibilityValue(status(muscle).title)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

public struct FitnessRootView: View {
    @State private var store = FitnessStore()
    @State private var side: BodySide = .front
    @State private var selection: [MuscleGroup] = []
    @State private var plan: WorkoutPlan?

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: DS.Spacing.m) {
                Picker("Ansicht", selection: $side) {
                    ForEach(BodySide.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, DS.Spacing.m)

                MuscleMapView(
                    side: side,
                    selection: Set(selection),
                    status: store.status,
                    onTap: toggle
                )
                .frame(maxHeight: 420)
                .padding(.horizontal, DS.Spacing.m)

                legend

                if !selection.isEmpty {
                    Button {
                        plan = WorkoutPlanner.plan(for: selection, lastTrained: store.lastTrained)
                    } label: {
                        Text("Training für \(selection.map(\.title).joined(separator: " und ")) erstellen")
                            .frame(maxWidth: .infinity, minHeight: DS.minTouchTarget)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal, DS.Spacing.m)
                }

                if let plan { planCard(plan) }

                ForEach(selection) { muscle in muscleCard(muscle) }
            }
            .padding(.vertical, DS.Spacing.m)
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(AppModule.fitness.title)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func toggle(_ muscle: MuscleGroup) {
        if let index = selection.firstIndex(of: muscle) {
            selection.remove(at: index)
        } else {
            selection.append(muscle)
        }
        plan = nil
    }

    private var legend: some View {
        HStack(spacing: DS.Spacing.m) {
            ForEach([RecoveryStatus.ready, .partial, .recovering], id: \.self) { status in
                Label {
                    Text(status.title)
                } icon: {
                    Circle().fill(status.color).frame(width: 10, height: 10)
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
        }
    }

    private func muscleCard(_ muscle: MuscleGroup) -> some View {
        let status = store.status(muscle)
        return VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text(muscle.title).font(.headline)
            Text("\(status.title) · zuletzt \(store.lastTrainedText(muscle))")
                .font(.subheadline)
                .foregroundStyle(status.color)
            ForEach(muscle.exercises, id: \.self) { exercise in
                Label(exercise, systemImage: "dumbbell")
            }
            Button("Heute trainiert") { store.markTrained(muscle) }
                .buttonStyle(.bordered)
        }
        .donnaCard()
        .padding(.horizontal, DS.Spacing.m)
    }

    private func planCard(_ plan: WorkoutPlan) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text("Dein Training").font(.headline)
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
                    Text("\(item.sets) × \(item.reps.lowerBound) bis \(item.reps.upperBound)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .donnaCard()
        .padding(.horizontal, DS.Spacing.m)
    }
}
