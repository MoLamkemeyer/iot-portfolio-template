import SwiftUI
import DonnaCore
import DesignSystem

public struct FocusRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .focus,
            message: "Der Fokus-Wächter unterbricht Endlos-Scrollen und zeigt dir stattdessen dein Ziel."
        )
    }
}
