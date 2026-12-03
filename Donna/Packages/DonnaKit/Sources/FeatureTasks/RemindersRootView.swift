import SwiftUI
import DonnaCore
import DesignSystem

public struct RemindersRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .reminders,
            message: "Erinnerungen kommen pünktlich als Mitteilung, auf Wunsch auch in Apple Erinnerungen.",
            actionTitle: "Erinnerung anlegen"
        )
    }
}
