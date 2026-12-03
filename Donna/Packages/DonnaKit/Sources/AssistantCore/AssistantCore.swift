import Foundation
import DonnaCore

/// Platzhalter. Ab Meilenstein 6: Anbindung an den Backend-Proxy,
/// Werkzeuge (Tool Use), Gedaechtnis und Persoenlichkeit.
public enum AssistantPersonality: String, Codable, CaseIterable, Identifiable, Sendable {
    case strict, coach, relaxed

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .strict: return "Streng"
        case .coach: return "Coach"
        case .relaxed: return "Locker"
        }
    }
}
