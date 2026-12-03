import XCTest
@testable import DonnaCore

final class SidebarConfigurationTests: XCTestCase {
    func testDefaultContainsAllReorderableModulesWithoutSettings() {
        let config = SidebarConfiguration.default
        XCTAssertEqual(config.order, AppModule.reorderable)
        XCTAssertFalse(config.order.contains(.settings))
        XCTAssertEqual(config.visibleModules.count, AppModule.allCases.count - 1)
    }

    func testHideAndShow() {
        var config = SidebarConfiguration.default
        config.setVisible(.fitness, false)
        XCTAssertFalse(config.visibleModules.contains(.fitness))
        XCTAssertTrue(config.order.contains(.fitness), "Ausgeblendet heisst nicht geloescht")
        config.setVisible(.fitness, true)
        XCTAssertTrue(config.visibleModules.contains(.fitness))
    }

    func testSettingsCannotBeHidden() {
        var config = SidebarConfiguration.default
        config.setVisible(.settings, false)
        XCTAssertTrue(config.hidden.isEmpty)
    }

    func testMoveDownMatchesSwiftUISemantics() {
        var config = SidebarConfiguration(order: [.notes, .tasks, .reminders, .calendar])
        // Erstes Element hinter das dritte ziehen: SwiftUI liefert toOffset 3.
        config.move(fromOffsets: [0], toOffset: 3)
        XCTAssertEqual(Array(config.order.prefix(4)), [.tasks, .reminders, .notes, .calendar])
    }

    func testMoveUp() {
        var config = SidebarConfiguration(order: [.notes, .tasks, .reminders, .calendar])
        config.move(fromOffsets: [3], toOffset: 0)
        XCTAssertEqual(Array(config.order.prefix(4)), [.calendar, .notes, .tasks, .reminders])
    }

    func testMoveWithInvalidIndexIsIgnored() {
        var config = SidebarConfiguration.default
        let before = config
        config.move(fromOffsets: [99], toOffset: 0)
        XCTAssertEqual(config, before)
    }

    func testNormalizeRemovesDuplicatesAndAppendsMissing() {
        let config = SidebarConfiguration(order: [.focus, .focus, .settings, .notes])
        XCTAssertEqual(config.order.first, .focus)
        XCTAssertEqual(config.order.filter { $0 == .focus }.count, 1)
        XCTAssertFalse(config.order.contains(.settings))
        XCTAssertEqual(Set(config.order), Set(AppModule.reorderable))
    }

    func testCodableRoundTrip() throws {
        var config = SidebarConfiguration.default
        config.move(fromOffsets: [5], toOffset: 0)
        config.setVisible(.reading, false)
        let data = try JSONEncoder().encode(config)
        let decoded = try JSONDecoder().decode(SidebarConfiguration.self, from: data)
        XCTAssertEqual(decoded, config)
    }

    func testDecodingIgnoresUnknownModules() throws {
        let json = #"{"order":["focus","oldModule","notes"],"hidden":["oldModule","notes"]}"#
        let decoded = try JSONDecoder().decode(SidebarConfiguration.self, from: Data(json.utf8))
        XCTAssertEqual(Array(decoded.order.prefix(2)), [.focus, .notes])
        XCTAssertEqual(decoded.hidden, [.notes])
    }
}

final class CoreBasicsTests: XCTestCase {
    func testCalendarModuleMapsToCalendarTab() {
        XCTAssertEqual(Destination.module(.calendar).normalized, .tab(.calendar))
        XCTAssertEqual(Destination.module(.notes).normalized, .module(.notes))
    }

    func testModuleIconsAreUnique() {
        let icons = AppModule.allCases.map(\.systemImage)
        XCTAssertEqual(Set(icons).count, icons.count)
    }

    func testGreeting() {
        XCTAssertEqual(Greeting.forHour(7), "Guten Morgen")
        XCTAssertEqual(Greeting.forHour(13), "Hallo")
        XCTAssertEqual(Greeting.forHour(19), "Guten Abend")
        XCTAssertEqual(Greeting.forHour(2), "Gute Nacht")
    }

    func testSevenDefaultLifeAreas() {
        XCTAssertEqual(LifeAreaPreset.defaults.count, 7)
    }
}
