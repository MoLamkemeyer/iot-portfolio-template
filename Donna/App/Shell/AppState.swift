import Foundation
import Observation
import DonnaCore

/// Globaler UI-Zustand: wo der Nutzer ist und wie die Seitenleiste aussieht.
/// Fachliche Daten (Aufgaben, Notizen ...) kommen ab Meilenstein 2 in SwiftData.
@Observable
final class AppState {
    var destination: Destination = .tab(.today)
    var isSidebarOpen = false
    var isQuickInputPresented = false
    var isVoiceInputPresented = false

    private(set) var sidebar: SidebarConfiguration
    private(set) var appearance: AppearanceMode

    @ObservationIgnored private let defaults: UserDefaults

    private enum Keys {
        static let sidebar = "donna.sidebar"
        static let appearance = "donna.appearance"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Keys.sidebar),
           let stored = try? JSONDecoder().decode(SidebarConfiguration.self, from: data) {
            sidebar = stored
        } else {
            sidebar = .default
        }
        appearance = defaults.string(forKey: Keys.appearance).flatMap(AppearanceMode.init(rawValue:)) ?? .system
    }

    // MARK: Navigation

    func navigate(to destination: Destination) {
        self.destination = destination.normalized
        isSidebarOpen = false
    }

    func select(_ tab: MainTab) { navigate(to: .tab(tab)) }

    func open(_ module: AppModule) { navigate(to: .module(module)) }

    // MARK: Einstellungen

    func updateSidebar(_ change: (inout SidebarConfiguration) -> Void) {
        change(&sidebar)
        if let data = try? JSONEncoder().encode(sidebar) {
            defaults.set(data, forKey: Keys.sidebar)
        }
    }

    func setAppearance(_ mode: AppearanceMode) {
        appearance = mode
        defaults.set(mode.rawValue, forKey: Keys.appearance)
    }
}
