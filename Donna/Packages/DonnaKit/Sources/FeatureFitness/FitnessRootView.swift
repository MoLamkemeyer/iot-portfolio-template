import SwiftUI
import DonnaCore
import DesignSystem

public struct FitnessRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .fitness,
            message: "Tippe bald auf einen Muskel, um passende Übungen und deinen Erholungsstatus zu sehen."
        )
    }
}
