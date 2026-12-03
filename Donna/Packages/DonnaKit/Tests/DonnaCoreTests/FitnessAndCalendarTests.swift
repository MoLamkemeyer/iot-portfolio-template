import XCTest
@testable import DonnaCore

final class FitnessTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func hoursAgo(_ h: Double) -> Date { now.addingTimeInterval(-h * 3600) }

    func testAllSeventeenMuscleGroupsHaveExercisesAndASide() {
        XCTAssertEqual(MuscleGroup.allCases.count, 17)
        for muscle in MuscleGroup.allCases {
            XCTAssertFalse(muscle.exercises.isEmpty, muscle.title)
            XCTAssertFalse(muscle.sides.isEmpty, muscle.title)
        }
    }

    func testRecoveryThresholds() {
        XCTAssertEqual(RecoveryStatus.of(lastTrained: nil, now: now), .ready)
        XCTAssertEqual(RecoveryStatus.of(lastTrained: hoursAgo(20), now: now), .recovering)
        XCTAssertEqual(RecoveryStatus.of(lastTrained: hoursAgo(50), now: now), .partial)
        XCTAssertEqual(RecoveryStatus.of(lastTrained: hoursAgo(80), now: now), .ready)
    }

    func testPlanForChestAndTriceps() {
        let plan = WorkoutPlanner.plan(for: [.chest, .triceps], lastTrained: [:], now: now)
        XCTAssertEqual(plan.items.map(\.exercise), ["Bankdrücken", "Liegestütze", "Dips", "Trizepsdrücken am Kabel"])
        XCTAssertTrue(plan.stillRecovering.isEmpty)
    }

    func testPlanSkipsDuplicateExercisesAndWarns() {
        let plan = WorkoutPlanner.plan(for: [.glutes, .quads], lastTrained: [.quads: hoursAgo(10)], now: now)
        XCTAssertEqual(plan.items.filter { $0.exercise == "Kniebeugen" }.count, 1)
        XCTAssertEqual(plan.stillRecovering, [.quads])
    }

    func testSingleMuscleGetsThreeExercises() {
        XCTAssertEqual(WorkoutPlanner.plan(for: [.chest], lastTrained: [:], now: now).items.count, 3)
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
        // A dauert lange, B liegt darin, C ueberschneidet sich ebenfalls noch mit A.
        let conflicts = ConflictDetector.conflicts(in: [entry("A", 0, 240), entry("B", 30, 60), entry("C", 120, 150)])
        XCTAssertEqual(conflicts.count, 2)
        XCTAssertEqual(conflicts.last?.earlier.title, "A")
    }
}
