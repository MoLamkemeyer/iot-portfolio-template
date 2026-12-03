import Foundation

// MARK: - Belastungsart

public enum TrainingZone: String, Codable, Sendable {
    case maxStrength, hypertrophy, strengthEndurance, endurance

    public init(reps: Int) {
        switch reps {
        case ...5: self = .maxStrength
        case 6...12: self = .hypertrophy
        case 13...20: self = .strengthEndurance
        default: self = .endurance
        }
    }

    public var title: String {
        switch self {
        case .maxStrength: return "Maximalkraft"
        case .hypertrophy: return "Muskelaufbau"
        case .strengthEndurance: return "Kraftausdauer"
        case .endurance: return "Ausdauer"
        }
    }

    public var range: String {
        switch self {
        case .maxStrength: return "1 bis 5 Wdh."
        case .hypertrophy: return "6 bis 12 Wdh."
        case .strengthEndurance: return "13 bis 20 Wdh."
        case .endurance: return "über 20 Wdh."
        }
    }
}

/// Einordnung eines Satzes, z. B. „5 × 100 kg, 9/10: Maximalkraft, ca. 120 kg Maximalgewicht“.
public struct SetAnalysis: Equatable, Sendable {
    public let zone: TrainingZone
    public let estimatedOneRepMax: Double
    /// Anteil am besten bisherigen Maximalgewicht der Uebung (0...1), falls bekannt.
    public let percentOfBest: Double?
    public let repsInReserve: Int

    public init(set: SetEntry, bestOneRepMax: Double) {
        zone = set.zone
        estimatedOneRepMax = set.estimatedOneRepMax
        repsInReserve = set.repsInReserve
        percentOfBest = bestOneRepMax > 0 && set.weightKg > 0 ? set.weightKg / bestOneRepMax : nil
    }

    public var summary: String {
        var parts = [zone.title]
        if estimatedOneRepMax > 0 { parts.append("ca. \(Weight.format(estimatedOneRepMax.rounded())) kg Maximalgewicht") }
        if let percentOfBest { parts.append("\(Int((percentOfBest * 100).rounded())) % deines Besten") }
        parts.append(repsInReserve == 0 ? "bis ans Limit" : "noch \(repsInReserve) Wdh. im Tank")
        return parts.joined(separator: ", ")
    }
}

public enum Weight {
    /// 42.5 -> "42,5", 40 -> "40"
    public static func format(_ kg: Double) -> String {
        if kg == kg.rounded() { return String(Int(kg)) }
        return String(format: "%.1f", kg).replacingOccurrences(of: ".", with: ",")
    }

    public static func round(_ kg: Double, to increment: Double) -> Double {
        guard increment > 0 else { return kg }
        return max(0, (kg / increment).rounded() * increment)
    }
}

// MARK: - Erholung

public struct MuscleRecovery: Equatable, Sendable {
    public let muscle: MuscleGroup
    public let trainedAt: Date
    public let requiredHours: Double
    public let hardSets: Double

    public var readyAt: Date { trainedAt.addingTimeInterval(requiredHours * 3600) }

    public func status(at now: Date = .now) -> RecoveryStatus {
        let remaining = readyAt.timeIntervalSince(now) / 3600
        if remaining <= 0 { return .ready }
        // Im letzten Drittel der Erholungszeit gilt der Muskel als teilweise erholt.
        return remaining > requiredHours / 3 ? .recovering : .partial
    }

    public func hoursLeft(at now: Date = .now) -> Int {
        max(0, Int(ceil(readyAt.timeIntervalSince(now) / 3600)))
    }
}

public enum RecoveryCalculator {
    /// Erholungszeit eines Muskels nach einer Einheit.
    /// Grundzeit (24/48/72 h) x Intensitaet x Umfang x Belastungsart, begrenzt auf 12 bis 96 h.
    /// - Intensitaet: 8/10 = 1,0; je Punkt mehr oder weniger 12 %.
    /// - Umfang (harte Saetze): bis 3: 0,8; bis 6: 1,0; bis 10: 1,2; darueber 1,35.
    /// - Belastungsart: schwere Saetze (bis 5 Wdh.) 1,1; Kraftausdauer/Ausdauer (ueber 15 Wdh.) 0,9.
    public static func requiredHours(base: Double, hardSets: Double, averageRPE: Double, averageReps: Double) -> Double {
        let intensity = 1 + 0.12 * (averageRPE - 8)
        let volume: Double
        switch hardSets {
        case ..<3.5: volume = 0.8
        case ..<6.5: volume = 1.0
        case ..<10.5: volume = 1.2
        default: volume = 1.35
        }
        let zone: Double = averageReps <= 5 ? 1.1 : (averageReps > 15 ? 0.9 : 1.0)
        return min(96, max(12, (base * intensity * volume * zone).rounded()))
    }

    /// Belastung pro Muskel in einer Einheit.
    public static func loads(of session: WorkoutSession, exercises: (String) -> Exercise?) -> [MuscleRecovery] {
        var hard: [MuscleGroup: Double] = [:]
        var rpeSum: [MuscleGroup: Double] = [:]
        var repSum: [MuscleGroup: Double] = [:]
        var weightSum: [MuscleGroup: Double] = [:]

        for log in session.logs {
            guard let exercise = exercises(log.exerciseId) else { continue }
            for set in log.sets where set.reps > 0 {
                for muscle in exercise.muscles {
                    let w = exercise.involvement(of: muscle)
                    hard[muscle, default: 0] += w * set.hardness
                    rpeSum[muscle, default: 0] += w * Double(set.effectiveRPE)
                    repSum[muscle, default: 0] += w * Double(set.reps)
                    weightSum[muscle, default: 0] += w
                }
            }
        }

        return hard.compactMap { muscle, hardSets in
            guard let total = weightSum[muscle], total > 0 else { return nil }
            let hours = requiredHours(
                base: muscle.baseRecoveryHours,
                hardSets: hardSets,
                averageRPE: (rpeSum[muscle] ?? 0) / total,
                averageReps: (repSum[muscle] ?? 0) / total
            )
            return MuscleRecovery(muscle: muscle, trainedAt: session.date, requiredHours: hours, hardSets: hardSets)
        }
        .sorted { $0.muscle.rawValue < $1.muscle.rawValue }
    }

    /// Je Muskel die Einheit, deren Erholung am laengsten dauert.
    public static func recovery(sessions: [WorkoutSession], exercises: (String) -> Exercise?) -> [MuscleGroup: MuscleRecovery] {
        var result: [MuscleGroup: MuscleRecovery] = [:]
        for session in sessions {
            for load in loads(of: session, exercises: exercises) {
                if let existing = result[load.muscle], existing.readyAt >= load.readyAt { continue }
                result[load.muscle] = load
            }
        }
        return result
    }
}

// MARK: - Belastungssteuerung

public struct ProgressionSuggestion: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case firstTime, increaseWeight, addReps, keep, reduce, reduceForRecovery
    }

    public let kind: Kind
    public let sets: Int
    public let reps: Int
    public let weightKg: Double
    public let reason: String

    public var target: String {
        weightKg > 0 ? "\(sets) × \(reps) mit \(Weight.format(weightKg)) kg" : "\(sets) × \(reps) mit Körpergewicht"
    }
}

public enum ProgressionAdvisor {
    /// Regeln (doppelte Progression, gesteuert ueber die Bewertung 1 bis 10):
    /// - Obere Wiederholungszahl geschafft und hoechstens 8/10: Gewicht hoch, Wiederholungen zurueck auf unten.
    /// - Hoechstens 7/10: Gewicht hoch, gleiche Wiederholungen.
    /// - 8 oder 9/10: gleiches Gewicht, eine Wiederholung mehr.
    /// - 10/10: 5 % leichter.
    /// - Hauptmuskel erholt sich noch: 10 % leichter.
    public static func suggest(
        exercise: Exercise,
        lastLog: ExerciseLog?,
        targetReps: ClosedRange<Int>,
        targetSets: Int,
        recovering: Bool
    ) -> ProgressionSuggestion {
        guard let top = lastLog?.topSet else {
            return .init(kind: .firstTime, sets: targetSets, reps: targetReps.lowerBound, weightKg: 0,
                         reason: "Erstes Mal: Gewicht wählen, mit dem \(targetReps.lowerBound) Wdh. sauber gehen, danach bewerten.")
        }
        let inc = exercise.incrementKg
        var kind: ProgressionSuggestion.Kind
        var reps = top.reps
        var weight = top.weightKg
        var reason: String
        let bodyweight = top.weightKg == 0

        if top.effectiveRPE >= 10 {
            kind = .reduce
            weight = Weight.round(weight * 0.95, to: inc)
            reason = "Letztes Mal 10/10. Etwas leichter, damit die Technik sauber bleibt."
        } else if top.reps >= targetReps.upperBound && top.effectiveRPE <= 8 {
            if bodyweight {
                kind = .addReps
                reps = top.reps + 1
                reason = "Obere Wiederholungszahl geschafft. Eine mehr oder Zusatzgewicht nehmen."
            } else {
                kind = .increaseWeight
                weight += inc
                reps = targetReps.lowerBound
                reason = "\(top.reps) Wdh. bei \(top.effectiveRPE)/10 geschafft. Gewicht hoch, Wiederholungen zurück auf \(targetReps.lowerBound)."
            }
        } else if top.effectiveRPE <= 7 && !bodyweight {
            kind = .increaseWeight
            weight += inc
            reason = "Letztes Mal nur \(top.effectiveRPE)/10. Da geht mehr Gewicht."
        } else {
            kind = top.reps < targetReps.upperBound ? .addReps : .keep
            reps = min(top.reps + 1, max(targetReps.upperBound, top.reps))
            reason = "Letztes Mal \(top.effectiveRPE)/10. Gleiches Gewicht, eine Wiederholung mehr."
        }

        if recovering {
            kind = .reduceForRecovery
            if !bodyweight { weight = Weight.round(weight * 0.9, to: inc) }
            reason = "Muskel noch nicht erholt: 10 % leichter oder später trainieren."
        }
        return .init(kind: kind, sets: max(targetSets, 1), reps: max(1, reps), weightKg: weight, reason: reason)
    }
}
