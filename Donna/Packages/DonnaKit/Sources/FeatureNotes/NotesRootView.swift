import SwiftUI
import DonnaCore
import DesignSystem

public struct NotesRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .notes,
            message: "Halte Gedanken fest, per Text oder Sprache. Aus jeder Notiz kann später eine Aufgabe oder ein Ziel werden.",
            actionTitle: "Erste Notiz anlegen"
        )
    }
}
