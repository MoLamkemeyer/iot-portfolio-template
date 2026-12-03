import Foundation

/// Vorgabe fuer einen Lebensbereich. Ab Meilenstein 2 werden daraus
/// gespeicherte `LifeArea`-Objekte (SwiftData), die der Nutzer anpasst.
public struct LifeAreaPreset: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let systemImage: String
    public let accent: AccentToken

    public init(id: String, name: String, systemImage: String, accent: AccentToken) {
        self.id = id
        self.name = name
        self.systemImage = systemImage
        self.accent = accent
    }

    public static let defaults: [LifeAreaPreset] = [
        .init(id: "travel", name: "Reisen", systemImage: "airplane", accent: .teal),
        .init(id: "sport", name: "Sport", systemImage: "figure.run", accent: .green),
        .init(id: "family", name: "Familie", systemImage: "figure.2.and.child.holdinghands", accent: .orange),
        .init(id: "career", name: "Karriere", systemImage: "briefcase", accent: .blue),
        .init(id: "home", name: "Zuhause", systemImage: "house", accent: .brown),
        .init(id: "leisure", name: "Freizeit", systemImage: "sparkles", accent: .purple),
        .init(id: "giving", name: "Zurückgeben", systemImage: "heart", accent: .pink),
    ]
}

public enum Greeting {
    /// Begruessung passend zur Tageszeit (Stunde 0 bis 23).
    public static func forHour(_ hour: Int) -> String {
        switch hour {
        case 5..<11: return "Guten Morgen"
        case 11..<17: return "Hallo"
        case 17..<22: return "Guten Abend"
        default: return "Gute Nacht"
        }
    }
}
