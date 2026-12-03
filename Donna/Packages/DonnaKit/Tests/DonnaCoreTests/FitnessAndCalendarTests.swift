import XCTest
@testable import DonnaCore

final class FitnessTests: XCTestCase {
    func testAllSeventeenMuscleGroupsHaveExercisesAndASide() {
        XCTAssertEqual(MuscleGroup.allCases.count, 17)
        for muscle in MuscleGroup.allCases {
            XCTAssertFalse(muscle.exercises.isEmpty, muscle.title)
            XCTAssertFalse(muscle.sides.isEmpty, muscle.title)
        }
    }

    func testCatalogIdsAreUnique() {
        let ids = ExerciseCatalog.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testPlanForChestAndTriceps() {
        let plan = WorkoutPlanner.plan(for: [.chest, .triceps]) { _ in .ready }
        XCTAssertEqual(plan.items.map(\.exercise), ["Bankdrücken", "Liegestütze", "Dips", "Trizepsdrücken am Kabel"])
        XCTAssertTrue(plan.stillRecovering.isEmpty)
    }

    func testPlanSkipsDuplicateExercisesAndWarns() {
        let plan = WorkoutPlanner.plan(for: [.glutes, .quads]) { $0 == .quads ? .recovering : .ready }
        XCTAssertEqual(plan.items.filter { $0.exercise == "Kniebeugen" }.count, 1)
        XCTAssertEqual(plan.stillRecovering, [.quads])
    }

    func testSingleMuscleGetsThreeExercises() {
        XCTAssertEqual(WorkoutPlanner.plan(for: [.chest]) { _ in .ready }.items.count, 3)
    }
}

final class TrainingScienceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let data = FitnessData()

    func testZonesFromUserExamples() {
        // 20 Wdh. Bankdruecken mit 40 kg ist Kraftausdauer, nicht reine Ausdauer.
        XCTAssertEqual(SetEntry(reps: 20, weightKg: 40, rpe: 8).zone, .strengthEndurance)
        XCTAssertEqual(SetEntry(reps: 5, weightKg: 100, rpe: 9).zone, .maxStrength)
        XCTAssertEqual(SetEntry(reps: 10, weightKg: 60).zone, .hypertrophy)
        XCTAssertEqual(SetEntry(reps: 25, weightKg: 20).zone, .endurance)
    }

    func testEstimatedOneRepMaxUsesReserve() {
        // 5 x 100 kg bei 9/10 -> 6 moeglich -> 100 * (1 + 6/30) = 120
        XCTAssertEqual(SetEntry(reps: 5, weightKg: 100, rpe: 9).estimatedOneRepMax, 120, accuracy: 0.01)
        // 20 x 40 kg bei 8/10 -> 22 moeglich -> ca. 69,3
        XCTAssertEqual(SetEntry(reps: 20, weightKg: 40, rpe: 8).estimatedOneRepMax, 69.33, accuracy: 0.01)
        XCTAssertEqual(SetEntry(reps: 1, weightKg: 140, rpe: 10).estimatedOneRepMax, 140)
        XCTAssertEqual(SetEntry(reps: 10, weightKg: 0).estimatedOneRepMax, 0)
    }

    func testUnratedSetCountsAsSeven() {
        XCTAssertEqual(SetEntry(reps: 8, weightKg: 50).effectiveRPE, 7)
    }

    func testRequiredHoursFormula() {
        // Normales hartes Brusttraining: 5 harte Saetze, 8/10, 10 Wdh. -> Grundzeit
        XCTAssertEqual(RecoveryCalculator.requiredHours(base: 48, hardSets: 5, averageRPE: 8, averageReps: 10), 48)
        // Schwer: 4 Saetze 5 x 100 kg bei 9/10 -> 48 * 1,12 * 1,0 * 1,1 = 59
        XCTAssertEqual(RecoveryCalculator.requiredHours(base: 48, hardSets: 4, averageRPE: 9, averageReps: 5), 59)
        // Kraftausdauer: 3 Saetze 20 Wdh. bei 8/10 -> 48 * 1 * 0,8 * 0,9 = 35
        XCTAssertEqual(RecoveryCalculator.requiredHours(base: 48, hardSets: 3, averageRPE: 8, averageReps: 20), 35)
        // Grenzen
        XCTAssertEqual(RecoveryCalculator.requiredHours(base: 24, hardSets: 1, averageRPE: 3, averageReps: 20), 12)
        XCTAssertEqual(RecoveryCalculator.requiredHours(base: 72, hardSets: 20, averageRPE: 10, averageReps: 3), 96)
    }

    func testSessionLoadsCountSecondaryMusclesHalf() {
        let session = WorkoutSession(date: now, title: "Push", logs: [
            ExerciseLog(exerciseId: "bench", sets: (0..<4).map { _ in SetEntry(reps: 5, weightKg: 100, rpe: 9) }),
        ])
        let loads = Dictionary(uniqueKeysWithValues: RecoveryCalculator.loads(of: session, exercises: data.exercise).map { ($0.muscle, $0) })
        XCTAssertEqual(loads[.chest]?.hardSets, 4)
        XCTAssertEqual(loads[.triceps]?.hardSets, 2)
        XCTAssertEqual(loads[.chest]?.requiredHours, 59)
        XCTAssertNil(loads[.quads])
    }

    func testRecoveryStatusOverTime() {
        let session = WorkoutSession(date: now, title: "Push", logs: [
            ExerciseLog(exerciseId: "bench", sets: (0..<5).map { _ in SetEntry(reps: 10, weightKg: 60, rpe: 8) }),
        ])
        let chest = RecoveryCalculator.recovery(sessions: [session], exercises: data.exercise)[.chest]!
        XCTAssertEqual(chest.requiredHours, 48)
        XCTAssertEqual(chest.status(at: now.addingTimeInterval(10 * 3600)), .recovering)
        XCTAssertEqual(chest.status(at: now.addingTimeInterval(40 * 3600)), .partial)
        XCTAssertEqual(chest.status(at: now.addingTimeInterval(49 * 3600)), .ready)
    }

    func testProgressionRules() {
        let bench = data.exercise("bench")!
        func log(_ reps: Int, _ kg: Double, _ rpe: Int?) -> ExerciseLog {
            ExerciseLog(exerciseId: "bench", sets: [SetEntry(reps: reps, weightKg: kg, rpe: rpe)])
        }
        let up = ProgressionAdvisor.suggest(exercise: bench, lastLog: log(12, 60, 8), targetReps: 8...12, targetSets: 3, recovering: false)
        XCTAssertEqual(up.kind, .increaseWeight)
        XCTAssertEqual(up.weightKg, 62.5)
        XCTAssertEqual(up.reps, 8)

        let easy = ProgressionAdvisor.suggest(exercise: bench, lastLog: log(8, 60, 6), targetReps: 8...12, targetSets: 3, recovering: false)
        XCTAssertEqual(easy.kind, .increaseWeight)
        XCTAssertEqual(easy.reps, 8)

        let hard = ProgressionAdvisor.suggest(exercise: bench, lastLog: log(9, 60, 9), targetReps: 8...12, targetSets: 3, recovering: false)
        XCTAssertEqual(hard.kind, .addReps)
        XCTAssertEqual(hard.reps, 10)
        XCTAssertEqual(hard.weightKg, 60)

        let failure = ProgressionAdvisor.suggest(exercise: bench, lastLog: log(8, 60, 10), targetReps: 8...12, targetSets: 3, recovering: false)
        XCTAssertEqual(failure.kind, .reduce)
        XCTAssertEqual(failure.weightKg, 57.5)

        let tired = ProgressionAdvisor.suggest(exercise: bench, lastLog: log(9, 60, 9), targetReps: 8...12, targetSets: 3, recovering: true)
        XCTAssertEqual(tired.kind, .reduceForRecovery)
        XCTAssertEqual(tired.weightKg, 55)

        let first = ProgressionAdvisor.suggest(exercise: bench, lastLog: nil, targetReps: 8...12, targetSets: 3, recovering: false)
        XCTAssertEqual(first.kind, .firstTime)
        XCTAssertEqual(first.target, "3 × 8 mit Körpergewicht")
    }

    func testStartSessionPrefillsFromHistory() {
        var data = FitnessData()
        let push = data.templates[0]
        let old = WorkoutSession(date: now.addingTimeInterval(-4 * 86400), title: "Push", logs: [
            ExerciseLog(exerciseId: "bench", isMain: true, sets: [SetEntry(reps: 8, weightKg: 80, rpe: 8)]),
        ])
        data.sessions = [old]
        let session = data.startSession(from: push, now: now)
        XCTAssertEqual(session.logs.count, push.items.count)
        let bench = session.logs.first { $0.exerciseId == "bench" }!
        XCTAssertTrue(bench.isMain)
        XCTAssertEqual(bench.sets.count, 4)
        // 8 Wdh. bei 8/10 im Bereich 5...8 -> obere Grenze erreicht -> +2,5 kg, zurueck auf 5
        XCTAssertEqual(bench.sets.first?.weightKg, 82.5)
        XCTAssertEqual(bench.sets.first?.reps, 5)
    }

    func testCustomExerciseAndSaveTemplate() {
        var data = FitnessData()
        let padel = data.addCustomExercise(name: " Medizinball-Würfe ", primary: [.obliques], secondary: [.obliques, .abs])
        XCTAssertEqual(padel.name, "Medizinball-Würfe")
        XCTAssertEqual(padel.secondary, [.abs], "Hauptmuskel nicht doppelt als Hilfsmuskel")
        XCTAssertNotNil(data.exercise(padel.id))

        let session = WorkoutSession(date: now, title: "Core", logs: [
            ExerciseLog(exerciseId: padel.id, isMain: true, sets: [SetEntry(reps: 10, weightKg: 4), SetEntry(reps: 12, weightKg: 4)]),
        ])
        let template = data.saveAsTemplate(session, name: "Core-Tag")
        XCTAssertEqual(template.items.first?.targetSets, 2)
        XCTAssertEqual(template.items.first?.targetReps, 10...12)
        XCTAssertEqual(data.templates.count, WorkoutTemplate.defaults.count + 1)

        data.archiveCustomExercise(padel.id)
        XCTAssertFalse(data.allExercises.contains { $0.id == padel.id })
        XCTAssertNotNil(data.exercise(padel.id), "Verlauf kennt die Uebung weiter")
        XCTAssertTrue(data.templates.last?.items.isEmpty ?? false)
    }

    func testCodableRoundTrip() throws {
        var data = FitnessData()
        data.addCustomExercise(name: "Test", primary: [.calves])
        data.sessions = [WorkoutSession(date: now, title: "A", logs: [ExerciseLog(exerciseId: "bench", sets: [SetEntry(reps: 5, weightKg: 90, rpe: 9)])])]
        let decoded = try JSONDecoder().decode(FitnessData.self, from: JSONEncoder().encode(data))
        XCTAssertEqual(decoded, data)
    }

    func testWeightFormat() {
        XCTAssertEqual(Weight.format(42.5), "42,5")
        XCTAssertEqual(Weight.format(40), "40")
        XCTAssertEqual(Weight.round(57, to: 2.5), 57.5)
    }
}

final class ConflictTests: XCTestCase {
    private let base = Date(timeIntervalSince1970: 1_800_000_000)
    private func entry(_ title: String, _ startMin: Double, _ endMin: Double, allDay: Bool = false) -> CalendarEntry {
        CalendarEntry(id: title, title: title, start: base.addingTimeInterval(startMin * 60),
                      end: base.addingTimeInterval(endMin * 60), isAllDay: allDay)
    }

    func testTightGapLikeTrainingBeforeVisit() {
        let conflicts = ConflictDetector.conflicts(in: [entry("Besuch", 60, 180), entry("Training", 0, 45)])
        XCTAssertEqual(conflicts.count, 1)
        XCTAssertEqual(conflicts.first?.kind, .tight(minutes: 15))
        XCTAssertEqual(conflicts.first?.earlier.title, "Training")
    }

    func testOverlap() {
        let conflicts = ConflictDetector.conflicts(in: [entry("A", 0, 60), entry("B", 30, 90)])
        XCTAssertEqual(conflicts.first?.kind, .overlap)
    }

    func testEnoughGapAndAllDayAreIgnored() {
        let conflicts = ConflictDetector.conflicts(in: [entry("A", 0, 60), entry("B", 120, 180), entry("Urlaub", 0, 1440, allDay: true)])
        XCTAssertTrue(conflicts.isEmpty)
    }

    func testLongEventStaysReference() {
        let conflicts = ConflictDetector.conflicts(in: [entry("A", 0, 240), entry("B", 30, 60), entry("C", 120, 150)])
        XCTAssertEqual(conflicts.count, 2)
        XCTAssertEqual(conflicts.last?.earlier.title, "A")
    }
}
