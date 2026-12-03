import Foundation

/// Reihenfolge und Sichtbarkeit der Seitenleiste, vom Nutzer anpassbar.
public struct SidebarConfiguration: Equatable, Sendable {
    public private(set) var order: [AppModule]
    public private(set) var hidden: Set<AppModule>

    public init(order: [AppModule], hidden: Set<AppModule> = []) {
        self.order = order
        self.hidden = hidden
        normalize()
    }

    public static let `default` = SidebarConfiguration(order: AppModule.reorderable)

    /// Sichtbare Module in Nutzer-Reihenfolge, ohne angepinnte Module.
    public var visibleModules: [AppModule] { order.filter { !hidden.contains($0) } }

    public func isVisible(_ module: AppModule) -> Bool { !hidden.contains(module) }

    public mutating func setVisible(_ module: AppModule, _ visible: Bool) {
        guard !module.isPinned else { return }
        if visible { hidden.remove(module) } else { hidden.insert(module) }
    }

    /// Gleiche Semantik wie SwiftUIs `onMove(fromOffsets:toOffset:)`.
    public mutating func move(fromOffsets source: [Int], toOffset destination: Int) {
        let indices = Array(Set(source)).sorted()
        guard !indices.isEmpty,
              indices.allSatisfy({ order.indices.contains($0) }),
              (0...order.count).contains(destination) else { return }
        let moving = indices.map { order[$0] }
        var result = order
        for index in indices.reversed() { result.remove(at: index) }
        let shift = indices.filter { $0 < destination }.count
        result.insert(contentsOf: moving, at: destination - shift)
        order = result
    }

    /// Entfernt Duplikate und angepinnte Module, haengt neu hinzugekommene
    /// Module (z. B. nach einem App-Update) hinten an.
    private mutating func normalize() {
        var seen = Set<AppModule>()
        order = order.filter { !$0.isPinned && seen.insert($0).inserted }
        for module in AppModule.reorderable where !seen.contains(module) {
            order.append(module)
        }
        hidden = hidden.filter { !$0.isPinned }
    }
}

extension SidebarConfiguration: Codable {
    private enum CodingKeys: String, CodingKey { case order, hidden }

    // Gespeichert als Strings, damit unbekannte (z. B. entfernte) Module
    // beim Laden ignoriert werden statt das ganze Dekodieren zu brechen.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let order = try container.decodeIfPresent([String].self, forKey: .order) ?? []
        let hidden = try container.decodeIfPresent([String].self, forKey: .hidden) ?? []
        self.init(
            order: order.compactMap(AppModule.init(rawValue:)),
            hidden: Set(hidden.compactMap(AppModule.init(rawValue:)))
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(order.map(\.rawValue), forKey: .order)
        try container.encode(hidden.map(\.rawValue).sorted(), forKey: .hidden)
    }
}
