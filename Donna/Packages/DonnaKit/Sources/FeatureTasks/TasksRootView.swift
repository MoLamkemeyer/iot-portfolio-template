import SwiftUI
import DonnaCore
import DesignSystem

public struct TasksRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .tasks,
            message: "Hier landen deine Aufgaben. Maximal 3 Hauptaufgaben pro Tag, der Rest ist Bonus.",
            actionTitle: "Aufgabe hinzufügen"
        )
    }
}
