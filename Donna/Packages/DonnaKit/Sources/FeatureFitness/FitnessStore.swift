import Foundation
import Observation
import DonnaCore

/// Haelt Uebungen, Trainingstage, Verlauf und das laufende Training.
/// Speichert alles lokal als JSON (Application Support), ab Meilenstein 2 in SwiftData.
@MainActor
@Observable
final class FitnessStore {
    private(set) var data: FitnessData
    var activeSession: WorkoutSession? {
        didSet { save() }
    }

    @ObservationIgnored private let url: URL

    private struct Persisted: Codable {
        var data: FitnessData
        var active: WorkoutSession?
    }

    init(url: URL? = nil) {
        let fileURL = url ?? FitnessStore.defaultURL
        self.url = fileURL
        if let raw = try? Data(contentsOf: fileURL),
           let stored = try? JSONDecoder().decode(Persisted.self, from: raw) {
            data = stored.data
            activeSession = stored.active
        } else {
            data = FitnessData()
            activeSession = nil
        }
    }

    private static var defaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("donna-fitness.json")
    }

    private func save() {
        guard let encoded = try? JSONEncoder().encode(Persisted(data: data, active: activeSession)) else { return }
        try? encoded.write(to: url, options: [.atomic, .completeFileProtection])
    }

    private func mutate(_ change: (inout FitnessData) -> Void) {
        change(&data)
        save()
    }

    // MARK: Abfragen

    var recovery: [MuscleGroup: MuscleRecovery] {
        RecoveryCalculator.recovery(sessions: data.sessions, exercises: data.exercise)
    }

    func status(_ muscle: MuscleGroup) -> RecoveryStatus {
        recovery[muscle]?.status() ?? .ready
    }

    func exercise(_ id: String) -> Exercise? { data.exercise(id) }

    func exercises(primary muscle: MuscleGroup) -> [Exercise] {
        data.allExercises.filter { $0.primary.contains(muscle) }
    }

    /// Vorschlag fuer eine Uebung im laufenden Training (aus dem letzten Mal).
    func suggestion(for log: ExerciseLog, in session: WorkoutSession) -> ProgressionSuggestion? {
        guard let ex = exercise(log.exerciseId) else { return nil }
        let item = data.templates.first { $0.id == session.templateId }?.items.first { $0.exerciseId == log.exerciseId }
        let recovering = ex.primary.contains { status($0) == .recovering }
        return ProgressionAdvisor.suggest(
            exercise: ex,
            lastLog: data.lastLog(for: ex.id, before: session.date),
            targetReps: item?.targetReps ?? 8...12,
            targetSets: item?.targetSets ?? max(1, log.sets.count),
            recovering: recovering
        )
    }

    func analysis(of set: SetEntry, exerciseId: String) -> SetAnalysis {
        SetAnalysis(set: set, bestOneRepMax: data.bestOneRepMax(for: exerciseId))
    }

    // MARK: Training

    func start(_ template: WorkoutTemplate) {
        activeSession = data.startSession(from: template)
    }

    func startEmpty() {
        activeSession = WorkoutSession(title: "Freies Training")
    }

    func start(plan: WorkoutPlan) {
        let ids = plan.items.compactMap { item in data.allExercises.first { $0.name == item.exercise }?.id }
        let template = WorkoutTemplate(name: "Training " + plan.items.map(\.muscle.title).uniqued().joined(separator: " und "),
                                       items: ids.map { TemplateItem(exerciseId: $0) })
        var session = data.startSession(from: template)
        session.templateId = nil
        activeSession = session
    }

    func addExercise(_ exercise: Exercise, toActive isMain: Bool = false) {
        guard var session = activeSession else { return }
        let suggestion = ProgressionAdvisor.suggest(
            exercise: exercise, lastLog: data.lastLog(for: exercise.id), targetReps: 8...12,
            targetSets: 3, recovering: exercise.primary.contains { status($0) == .recovering }
        )
        let sets = (0..<suggestion.sets).map { _ in SetEntry(reps: suggestion.reps, weightKg: suggestion.weightKg) }
        session.logs.append(ExerciseLog(exerciseId: exercise.id, isMain: isMain, sets: sets))
        activeSession = session
    }

    /// Speichert das Training im Verlauf. Leere Saetze (0 Wdh.) werden verworfen.
    func finishActive() {
        guard var session = activeSession else { return }
        session.logs = session.logs
            .map { log in var l = log; l.sets = l.sets.filter { $0.reps > 0 }; return l }
            .filter { !$0.sets.isEmpty }
        if !session.logs.isEmpty {
            mutate { $0.sessions.append(session) }
        }
        activeSession = nil
    }

    func discardActive() { activeSession = nil }

    // MARK: Verwaltung

    @discardableResult
    func addCustomExercise(name: String, primary: [MuscleGroup], secondary: [MuscleGroup], incrementKg: Double) -> Exercise {
        var created: Exercise?
        mutate { created = $0.addCustomExercise(name: name, primary: primary, secondary: secondary, incrementKg: incrementKg) }
        return created!
    }

    func deleteCustomExercise(_ id: String) {
        mutate { $0.archiveCustomExercise(id) }
    }

    func saveAsTemplate(_ session: WorkoutSession, name: String) {
        mutate { $0.saveAsTemplate(session, name: name) }
    }

    func update(_ template: WorkoutTemplate) {
        mutate { data in
            if let index = data.templates.firstIndex(where: { $0.id == template.id }) {
                data.templates[index] = template
            } else {
                data.templates.append(template)
            }
        }
    }

    func deleteTemplates(at offsets: IndexSet) {
        mutate { data in
            for index in offsets.sorted(by: >) { data.templates.remove(at: index) }
        }
    }

    func deleteSession(_ id: UUID) {
        mutate { $0.sessions.removeAll { $0.id == id } }
    }
}

extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
