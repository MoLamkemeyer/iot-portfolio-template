import Foundation

/// Farb-Token. Die konkrete Farbe (hell/dunkel) legt das DesignSystem fest.
public enum AccentToken: String, Codable, CaseIterable, Sendable {
    case blue, green, orange, red, yellow, pink, purple, indigo, teal, mint, cyan, brown, gray
}

/// Ein Eintrag der aufklappbaren Seitenleiste.
public enum AppModule: String, Codable, CaseIterable, Identifiable, Sendable {
    case notes, tasks, reminders, calendar, fitness, food, leisure, people, reading, focus, settings

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .notes: return "Notizen"
        case .tasks: return "Aufgaben"
        case .reminders: return "Erinnerungen"
        case .calendar: return "Kalender"
        case .fitness: return "Fitness"
        case .food: return "Ernährung und Rezepte"
        case .leisure: return "Freizeit"
        case .people: return "Menschen"
        case .reading: return "Lesen und Lernen"
        case .focus: return "Fokus-Wächter"
        case .settings: return "Einstellungen"
        }
    }

    /// SF-Symbol, eindeutig pro Modul.
    public var systemImage: String {
        switch self {
        case .notes: return "note.text"
        case .tasks: return "checklist"
        case .reminders: return "bell"
        case .calendar: return "calendar"
        case .fitness: return "figure.strengthtraining.traditional"
        case .food: return "fork.knife"
        case .leisure: return "figure.tennis"
        case .people: return "person.2"
        case .reading: return "book"
        case .focus: return "shield.lefthalf.filled"
        case .settings: return "gearshape"
        }
    }

    /// Feste Farbe pro Modul.
    public var accent: AccentToken {
        switch self {
        case .notes: return .yellow
        case .tasks: return .blue
        case .reminders: return .orange
        case .calendar: return .red
        case .fitness: return .green
        case .food: return .mint
        case .leisure: return .cyan
        case .people: return .pink
        case .reading: return .brown
        case .focus: return .indigo
        case .settings: return .gray
        }
    }

    /// Angepinnte Module stehen immer unten und lassen sich weder
    /// verschieben noch ausblenden (sonst kaeme man nie mehr in die Einstellungen).
    public var isPinned: Bool { self == .settings }

    public static var reorderable: [AppModule] { allCases.filter { !$0.isPinned } }
}

/// Die vier Ziele der unteren Tab-Leiste. Der Mikrofon-Button in der Mitte ist kein Tab.
public enum MainTab: String, Codable, CaseIterable, Identifiable, Sendable {
    case today, vision, calendar, profile

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .today: return "Heute"
        case .vision: return "Vision"
        case .calendar: return "Kalender"
        case .profile: return "Profil"
        }
    }

    public var systemImage: String {
        switch self {
        case .today: return "sun.max"
        case .vision: return "sparkles"
        case .calendar: return "calendar"
        case .profile: return "person.crop.circle"
        }
    }
}

/// Was gerade im Hauptbereich angezeigt wird.
public enum Destination: Hashable, Sendable {
    case tab(MainTab)
    case module(AppModule)

    /// Module, die auch ein Tab sind, werden auf den Tab abgebildet,
    /// damit die Tab-Leiste den richtigen Eintrag markiert.
    public var normalized: Destination {
        if case .module(.calendar) = self { return .tab(.calendar) }
        return self
    }
}

public enum AppearanceMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case system, light, dark

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Hell"
        case .dark: return "Dunkel"
        }
    }
}
