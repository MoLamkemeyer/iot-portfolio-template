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

    public var exercises: [String] {
        switch self {
        case .chest: return ["Bankdrücken", "Liegestütze", "Kurzhantel-Fliegende"]
        case .frontDelts: return ["Schulterdrücken", "Frontheben"]
        case .sideDelts: return ["Seitheben", "Aufrechtes Rudern"]
        case .rearDelts: return ["Reverse Flys", "Face Pulls"]
        case .biceps: return ["Langhantel-Curls", "Hammer-Curls"]
        case .triceps: return ["Dips", "Trizepsdrücken am Kabel", "Enges Bankdrücken"]
        case .forearms: return ["Farmer's Walk", "Handgelenk-Curls"]
        case .abs: return ["Crunches", "Plank", "Beinheben"]
        case .obliques: return ["Russian Twists", "Seitstütz"]
        case .traps: return ["Shrugs", "Face Pulls"]
        case .lats: return ["Klimmzüge", "Latziehen", "Rudern vorgebeugt"]
        case .lowerBack: return ["Kreuzheben", "Hyperextensions"]
        case .glutes: return ["Hip Thrusts", "Kniebeugen", "Ausfallschritte"]
        case .quads: return ["Kniebeugen", "Beinpresse", "Ausfallschritte"]
        case .hamstrings: return ["Rumänisches Kreuzheben", "Beinbeuger-Maschine"]
        case .adductors: return ["Sumo-Kniebeugen", "Adduktoren-Maschine"]
        case .calves: return ["Wadenheben stehend", "Wadenheben sitzend"]
        }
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

    /// Regel: unter 48 h erholt sich der Muskel noch, unter 72 h teilweise.
    /// Nie trainiert gilt als bereit.
    public static func of(lastTrained: Date?, now: Date = .now) -> RecoveryStatus {
        guard let lastTrained else { return .ready }
        let hours = now.timeIntervalSince(lastTrained) / 3600
        if hours < 48 { return .recovering }
        if hours < 72 { return .partial }
        return .ready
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
    /// Regelbasierter Plan: bei einem Muskel 3 Uebungen, sonst 2 pro Muskel,
    /// doppelte Uebungen (z. B. Kniebeugen fuer Gesaess und Quadrizeps) nur einmal.
    public static func plan(
        for muscles: [MuscleGroup],
        lastTrained: [MuscleGroup: Date],
        now: Date = .now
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
        let recovering = muscles.filter {
            RecoveryStatus.of(lastTrained: lastTrained[$0], now: now) == .recovering
        }
        return WorkoutPlan(items: items, stillRecovering: recovering)
    }
}
