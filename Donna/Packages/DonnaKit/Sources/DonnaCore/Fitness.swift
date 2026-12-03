import Foundation

public enum BodySide: String, Codable, CaseIterable, Sendable {
    case front, back

    public var title: String { self == .front ? "Vorne" : "Hinten" }
}

public enum MuscleGroup: String, Codable, CaseIterable, Identifiable, Sendable {
    case chest, frontDelts, sideDelts, rearDelts, biceps, triceps, forearms
    case abs, obliques, traps, lats, lowerBack, glutes, quads, hamstrings, adductors, calves

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .chest: return "Brust"
        case .frontDelts: return "Schulter vorne"
        case .sideDelts: return "Schulter seitlich"
        case .rearDelts: return "Schulter hinten"
        case .biceps: return "Bizeps"
        case .triceps: return "Trizeps"
        case .forearms: return "Unterarme"
        case .abs: return "Bauch"
        case .obliques: return "Seitliche Bauchmuskeln"
        case .traps: return "Oberer Rücken / Trapez"
        case .lats: return "Latissimus"
        case .lowerBack: return "Unterer Rücken"
        case .glutes: return "Gesäß"
        case .quads: return "Quadrizeps"
        case .hamstrings: return "Beinbeuger"
        case .adductors: return "Adduktoren"
        case .calves: return "Waden"
        }
    }

    /// Grund-Erholungszeit nach einem normalen harten Training (4 bis 6 harte Saetze, 8/10).
    /// Kleine Muskeln 24 h, mittlere 48 h, grosse und rumpfnahe 72 h.
    public var baseRecoveryHours: Double {
        switch self {
        case .forearms, .calves, .abs, .obliques, .sideDelts, .rearDelts: return 24
        case .chest, .frontDelts, .biceps, .triceps, .traps, .lats, .adductors: return 48
        case .quads, .hamstrings, .glutes, .lowerBack: return 72
        }
    }

    /// Uebungen aus dem Katalog, die diesen Muskel hauptsaechlich trainieren.
    public var exercises: [String] {
        ExerciseCatalog.all.filter { $0.primary.contains(self) }.map(\.name)
    }

    /// Auf welcher Ansicht der Muskel sichtbar ist.
    public var sides: Set<BodySide> {
        switch self {
        case .sideDelts, .forearms, .calves: return [.front, .back]
        case .chest, .frontDelts, .biceps, .abs, .obliques, .quads, .adductors: return [.front]
        default: return [.back]
        }
    }
}

public enum RecoveryStatus: String, Sendable {
    case ready, partial, recovering

    public var title: String {
        switch self {
        case .ready: return "Bereit"
        case .partial: return "Teilweise erholt"
        case .recovering: return "Erholt sich noch"
        }
    }
}

public struct WorkoutPlan: Equatable, Sendable {
    public struct Item: Equatable, Sendable {
        public let exercise: String
        public let muscle: MuscleGroup
        public let sets: Int
        public let reps: ClosedRange<Int>
    }

    public let items: [Item]
    /// Ausgewaehlte Muskeln, die sich noch erholen.
    public let stillRecovering: [MuscleGroup]
}

public enum WorkoutPlanner {
    /// Schnellplan aus der Muskelkarte: bei einem Muskel 3 Uebungen, sonst 2 pro Muskel,
    /// doppelte Uebungen (z. B. Kniebeugen fuer Gesaess und Quadrizeps) nur einmal.
    public static func plan(
        for muscles: [MuscleGroup],
        status: (MuscleGroup) -> RecoveryStatus
    ) -> WorkoutPlan {
        let perMuscle = muscles.count == 1 ? 3 : 2
        var seen = Set<String>()
        var items: [WorkoutPlan.Item] = []
        for muscle in muscles {
            let fresh = muscle.exercises.filter { !seen.contains($0) }.prefix(perMuscle)
            for exercise in fresh {
                seen.insert(exercise)
                items.append(.init(exercise: exercise, muscle: muscle, sets: 3, reps: 8...12))
            }
        }
        return WorkoutPlan(items: items, stillRecovering: muscles.filter { status($0) == .recovering })
    }
}
