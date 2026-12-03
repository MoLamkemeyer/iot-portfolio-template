import Foundation

// MARK: - Uebungen

/// Eine Uebung und welche Muskeln sie beansprucht.
/// Hauptmuskeln zaehlen voll, Hilfsmuskeln halb.
public struct Exercise: Codable, Identifiable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var primary: [MuscleGroup]
    public var secondary: [MuscleGroup]
    /// Kleinster sinnvoller Gewichtssprung (Langhantel Oberkoerper 2,5 kg, Beine 5 kg).
    public var incrementKg: Double
    public var isCustom: Bool
    /// Geloeschte eigene Uebungen bleiben fuer den Verlauf erhalten, tauchen aber nicht mehr auf.
    public var isArchived: Bool

    public init(
        id: String = UUID().uuidString,
        name: String,
        primary: [MuscleGroup],
        secondary: [MuscleGroup] = [],
        incrementKg: Double = 2.5,
        isCustom: Bool = true,
        isArchived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.primary = primary
        self.secondary = secondary.filter { !primary.contains($0) }
        self.incrementKg = incrementKg
        self.isCustom = isCustom
        self.isArchived = isArchived
    }

    public func involvement(of muscle: MuscleGroup) -> Double {
        if primary.contains(muscle) { return 1 }
        if secondary.contains(muscle) { return 0.5 }
        return 0
    }

    public var muscles: [MuscleGroup] { primary + secondary }
}

public enum ExerciseCatalog {
    private static func e(_ id: String, _ name: String, _ p: [MuscleGroup], _ s: [MuscleGroup] = [], _ inc: Double = 2.5) -> Exercise {
        Exercise(id: id, name: name, primary: p, secondary: s, incrementKg: inc, isCustom: false)
    }

    /// Standardkatalog. Eigene Uebungen kommen in `FitnessData.customExercises`.
    public static let all: [Exercise] = [
        e("bench", "Bankdrücken", [.chest], [.frontDelts, .triceps]),
        e("pushup", "Liegestütze", [.chest], [.frontDelts, .triceps, .abs]),
        e("dbfly", "Kurzhantel-Fliegende", [.chest], [.frontDelts], 2),
        e("inclinebench", "Schrägbankdrücken", [.chest, .frontDelts], [.triceps]),
        e("ohp", "Schulterdrücken", [.frontDelts], [.sideDelts, .triceps]),
        e("frontraise", "Frontheben", [.frontDelts], [], 1),
        e("lateralraise", "Seitheben", [.sideDelts], [], 1),
        e("uprightrow", "Aufrechtes Rudern", [.sideDelts, .traps], [.biceps]),
        e("reversefly", "Reverse Flys", [.rearDelts], [.traps], 1),
        e("facepull", "Face Pulls", [.rearDelts, .traps], [], 2.5),
        e("bbcurl", "Langhantel-Curls", [.biceps], [.forearms]),
        e("hammercurl", "Hammer-Curls", [.biceps, .forearms], [], 2),
        e("dips", "Dips", [.triceps, .chest], [.frontDelts]),
        e("pushdown", "Trizepsdrücken am Kabel", [.triceps]),
        e("closegrip", "Enges Bankdrücken", [.triceps], [.chest, .frontDelts]),
        e("farmer", "Farmer's Walk", [.forearms, .traps], [.abs], 5),
        e("wristcurl", "Handgelenk-Curls", [.forearms], [], 1),
        e("crunch", "Crunches", [.abs]),
        e("plank", "Plank", [.abs], [.obliques]),
        e("legraise", "Beinheben", [.abs], [.obliques]),
        e("russiantwist", "Russian Twists", [.obliques], [.abs], 2),
        e("sideplank", "Seitstütz", [.obliques], [.abs]),
        e("shrug", "Shrugs", [.traps], [.forearms], 5),
        e("pullup", "Klimmzüge", [.lats], [.biceps, .rearDelts]),
        e("latpulldown", "Latziehen", [.lats], [.biceps]),
        e("bbrow", "Rudern vorgebeugt", [.lats, .traps], [.rearDelts, .biceps, .lowerBack]),
        e("hipthrust", "Hip Thrusts", [.glutes], [.hamstrings], 5),
        e("squat", "Kniebeugen", [.quads, .glutes], [.adductors, .lowerBack], 5),
        e("lunge", "Ausfallschritte", [.quads, .glutes], [.adductors, .hamstrings], 2),
        e("legpress", "Beinpresse", [.quads], [.glutes], 5),
        e("deadlift", "Kreuzheben", [.lowerBack, .glutes, .hamstrings], [.quads, .traps, .forearms], 5),
        e("hyperext", "Hyperextensions", [.lowerBack], [.glutes, .hamstrings]),
        e("rdl", "Rumänisches Kreuzheben", [.hamstrings], [.glutes, .lowerBack], 5),
        e("legcurl", "Beinbeuger-Maschine", [.hamstrings]),
        e("sumosquat", "Sumo-Kniebeugen", [.adductors, .glutes], [.quads], 5),
        e("adductor", "Adduktoren-Maschine", [.adductors], [], 5),
        e("calfstand", "Wadenheben stehend", [.calves], [], 5),
        e("calfseated", "Wadenheben sitzend", [.calves], [], 5),
    ]
}

// MARK: - Saetze und Einheiten

public struct SetEntry: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var reps: Int
    /// 0 = Koerpergewicht
    public var weightKg: Double
    /// Gefuehlte Anstrengung 1 bis 10 (10 = keine Wiederholung mehr moeglich). Optional.
    public var rpe: Int?

    public init(id: UUID = UUID(), reps: Int, weightKg: Double, rpe: Int? = nil) {
        self.id = id
        self.reps = reps
        self.weightKg = weightKg
        self.rpe = rpe
    }

    /// Ohne Bewertung wird mit 7/10 gerechnet.
    public static let defaultRPE = 7

    public var effectiveRPE: Int { min(10, max(1, rpe ?? Self.defaultRPE)) }
    /// Wiederholungen, die noch moeglich gewesen waeren.
    public var repsInReserve: Int { 10 - effectiveRPE }
    public var zone: TrainingZone { TrainingZone(reps: reps) }
    public var volumeKg: Double { Double(reps) * weightKg }

    /// Geschaetztes Maximalgewicht fuer 1 Wiederholung (Epley, um die Reserve ergaenzt).
    public var estimatedOneRepMax: Double {
        guard weightKg > 0, reps > 0 else { return 0 }
        let possibleReps = reps + repsInReserve
        if possibleReps <= 1 { return weightKg }
        return weightKg * (1 + Double(possibleReps) / 30)
    }

    /// Wie stark der Satz als Trainingsreiz zaehlt. Saetze nahe am Muskelversagen zaehlen voll.
    public var hardness: Double {
        switch effectiveRPE {
        case 6...: return 1
        case 5: return 0.5
        default: return 0.25
        }
    }
}

public struct ExerciseLog: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var exerciseId: String
    public var isMain: Bool
    public var sets: [SetEntry]

    public init(id: UUID = UUID(), exerciseId: String, isMain: Bool = false, sets: [SetEntry] = []) {
        self.id = id
        self.exerciseId = exerciseId
        self.isMain = isMain
        self.sets = sets
    }

    /// Bester Satz nach geschaetztem Maximalgewicht (bei Koerpergewicht: meiste Wiederholungen).
    public var topSet: SetEntry? {
        sets.filter { $0.reps > 0 }.max {
            ($0.estimatedOneRepMax, Double($0.reps)) < ($1.estimatedOneRepMax, Double($1.reps))
        }
    }
}

public struct WorkoutSession: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var date: Date
    public var title: String
    public var templateId: UUID?
    public var logs: [ExerciseLog]

    public init(id: UUID = UUID(), date: Date = .now, title: String, templateId: UUID? = nil, logs: [ExerciseLog] = []) {
        self.id = id
        self.date = date
        self.title = title
        self.templateId = templateId
        self.logs = logs
    }
}

// MARK: - Trainingstage (Vorlagen)

public struct TemplateItem: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var exerciseId: String
    /// Hauptuebungen sind immer im Trainingstag, Bonus-Uebungen nur, wenn Zeit ist.
    public var isMain: Bool
    public var targetSets: Int
    public var targetReps: ClosedRange<Int>

    public init(id: UUID = UUID(), exerciseId: String, isMain: Bool = true, targetSets: Int = 3, targetReps: ClosedRange<Int> = 8...12) {
        self.id = id
        self.exerciseId = exerciseId
        self.isMain = isMain
        self.targetSets = targetSets
        self.targetReps = targetReps
    }
}

public struct WorkoutTemplate: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var name: String
    public var items: [TemplateItem]

    public init(id: UUID = UUID(), name: String, items: [TemplateItem]) {
        self.id = id
        self.name = name
        self.items = items
    }

    public static var defaults: [WorkoutTemplate] {
        [
            WorkoutTemplate(name: "Push (Brust, Schulter, Trizeps)", items: [
                TemplateItem(exerciseId: "bench", targetSets: 4, targetReps: 5...8),
                TemplateItem(exerciseId: "ohp", targetReps: 6...10),
                TemplateItem(exerciseId: "dips"),
                TemplateItem(exerciseId: "lateralraise", isMain: false, targetReps: 12...15),
                TemplateItem(exerciseId: "pushdown", isMain: false, targetReps: 10...15),
            ]),
            WorkoutTemplate(name: "Pull (Rücken, Bizeps)", items: [
                TemplateItem(exerciseId: "pullup", targetSets: 4, targetReps: 5...10),
                TemplateItem(exerciseId: "bbrow"),
                TemplateItem(exerciseId: "facepull", isMain: false, targetReps: 12...15),
                TemplateItem(exerciseId: "bbcurl", isMain: false),
            ]),
            WorkoutTemplate(name: "Beine", items: [
                TemplateItem(exerciseId: "squat", targetSets: 4, targetReps: 5...8),
                TemplateItem(exerciseId: "rdl"),
                TemplateItem(exerciseId: "legpress", isMain: false, targetReps: 10...15),
                TemplateItem(exerciseId: "calfstand", isMain: false, targetReps: 10...15),
            ]),
        ]
    }
}

// MARK: - Gesamtdaten

/// Alles, was Donna zum Training speichert. Wird als JSON lokal abgelegt
/// (ab Meilenstein 2 in SwiftData uebernommen).
public struct FitnessData: Codable, Equatable, Sendable {
    public var customExercises: [Exercise]
    public var templates: [WorkoutTemplate]
    public var sessions: [WorkoutSession]

    public init(customExercises: [Exercise] = [], templates: [WorkoutTemplate] = WorkoutTemplate.defaults, sessions: [WorkoutSession] = []) {
        self.customExercises = customExercises
        self.templates = templates
        self.sessions = sessions
    }

    public var allExercises: [Exercise] { ExerciseCatalog.all + customExercises.filter { !$0.isArchived } }

    public func exercise(_ id: String) -> Exercise? {
        customExercises.first { $0.id == id } ?? ExerciseCatalog.all.first { $0.id == id }
    }

    /// Letzter gespeicherter Eintrag einer Uebung (vor einem Datum).
    public func lastLog(for exerciseId: String, before date: Date = .distantFuture) -> ExerciseLog? {
        sessions
            .filter { $0.date < date }
            .sorted { $0.date > $1.date }
            .lazy
            .compactMap { $0.logs.first { $0.exerciseId == exerciseId && !$0.sets.isEmpty } }
            .first
    }

    /// Bestes geschaetztes Maximalgewicht einer Uebung ueber alle Einheiten.
    public func bestOneRepMax(for exerciseId: String) -> Double {
        sessions.flatMap(\.logs).filter { $0.exerciseId == exerciseId }
            .flatMap(\.sets).map(\.estimatedOneRepMax).max() ?? 0
    }

    @discardableResult
    public mutating func addCustomExercise(name: String, primary: [MuscleGroup], secondary: [MuscleGroup] = [], incrementKg: Double = 2.5) -> Exercise {
        let exercise = Exercise(name: name.trimmingCharacters(in: .whitespacesAndNewlines), primary: primary, secondary: secondary, incrementKg: incrementKg)
        customExercises.append(exercise)
        return exercise
    }

    /// Eigene Uebung ausblenden und aus allen Trainingstagen nehmen. Der Verlauf bleibt lesbar.
    public mutating func archiveCustomExercise(_ id: String) {
        guard let index = customExercises.firstIndex(where: { $0.id == id }) else { return }
        customExercises[index].isArchived = true
        for t in templates.indices { templates[t].items.removeAll { $0.exerciseId == id } }
    }

    /// Neue Einheit aus einem Trainingstag: alle Uebungen mit Vorschlaegen vorbelegt,
    /// damit kaum etwas getippt werden muss. Einzelnes kann danach geloescht werden.
    public func startSession(from template: WorkoutTemplate, now: Date = .now) -> WorkoutSession {
        let recovery = RecoveryCalculator.recovery(sessions: sessions, exercises: exercise)
        let logs: [ExerciseLog] = template.items.compactMap { item in
            guard let ex = exercise(item.exerciseId) else { return nil }
            let recovering = ex.primary.contains { recovery[$0]?.status(at: now) == .recovering }
            let suggestion = ProgressionAdvisor.suggest(
                exercise: ex, lastLog: lastLog(for: ex.id), targetReps: item.targetReps,
                targetSets: item.targetSets, recovering: recovering
            )
            let set = SetEntry(reps: suggestion.reps, weightKg: suggestion.weightKg)
            let sets = (0..<suggestion.sets).map { _ in SetEntry(reps: set.reps, weightKg: set.weightKg) }
            return ExerciseLog(exerciseId: ex.id, isMain: item.isMain, sets: sets)
        }
        return WorkoutSession(date: now, title: template.name, templateId: template.id, logs: logs)
    }

    /// Speichert eine Einheit als wiederverwendbaren Trainingstag.
    @discardableResult
    public mutating func saveAsTemplate(_ session: WorkoutSession, name: String) -> WorkoutTemplate {
        let items = session.logs.map { log -> TemplateItem in
            let reps = log.sets.map(\.reps).filter { $0 > 0 }
            let low = reps.min() ?? 8
            let high = max(reps.max() ?? 12, low + 2)
            return TemplateItem(exerciseId: log.exerciseId, isMain: log.isMain, targetSets: max(1, log.sets.count), targetReps: low...high)
        }
        let template = WorkoutTemplate(name: name, items: items)
        templates.append(template)
        return template
    }
}
