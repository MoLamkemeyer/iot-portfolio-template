import SwiftUI
import DonnaCore

/// Gestaltungs-Konstanten. Ruhig, viel Weissraum, Radius 20, weiche Schatten.
public enum DS {
    public static let cornerRadius: CGFloat = 20
    public static let minTouchTarget: CGFloat = 44

    public enum Spacing {
        public static let xs: CGFloat = 4
        public static let s: CGFloat = 8
        public static let m: CGFloat = 16
        public static let l: CGFloat = 24
        public static let xl: CGFloat = 32
    }

    public enum Colors {
        /// Hintergrund ganzer Screens (hell: leicht grau, dunkel: schwarz).
        public static let screenBackground = Color(.systemGroupedBackground)
        /// Hintergrund von Karten.
        public static let cardBackground = Color(.secondarySystemGroupedBackground)
        public static let shadow = Color.black.opacity(0.06)
    }
}

public extension AccentToken {
    /// Systemfarben passen sich automatisch an Hell- und Dunkelmodus an.
    var color: Color {
        switch self {
        case .blue: return .blue
        case .green: return .green
        case .orange: return .orange
        case .red: return .red
        case .yellow: return .yellow
        case .pink: return .pink
        case .purple: return .purple
        case .indigo: return .indigo
        case .teal: return .teal
        case .mint: return .mint
        case .cyan: return .cyan
        case .brown: return .brown
        case .gray: return .gray
        }
    }
}

public extension AppearanceMode {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Karten

public struct DonnaCardStyle: ViewModifier {
    public init() {}

    public func body(content: Content) -> some View {
        content
            .padding(DS.Spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: DS.cornerRadius, style: .continuous)
                    .fill(DS.Colors.cardBackground)
            )
            .shadow(color: DS.Colors.shadow, radius: 12, x: 0, y: 4)
    }
}

public extension View {
    /// Abgerundete Karte mit weichem Schatten.
    func donnaCard() -> some View { modifier(DonnaCardStyle()) }
}

// MARK: - Schnelleingabe als Environment-Aktion

/// Feature-Module kennen den App-Zustand nicht. Ueber diese Aktion koennen sie
/// trotzdem die Schnelleingabe oeffnen (z. B. aus einem leeren Zustand).
public struct QuickInputAction {
    private let handler: () -> Void

    public init(_ handler: @escaping () -> Void) { self.handler = handler }

    public func callAsFunction() { handler() }
}

private struct QuickInputActionKey: EnvironmentKey {
    static let defaultValue = QuickInputAction {}
}

public extension EnvironmentValues {
    var donnaQuickInput: QuickInputAction {
        get { self[QuickInputActionKey.self] }
        set { self[QuickInputActionKey.self] = newValue }
    }
}
