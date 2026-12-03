import SwiftUI
import DonnaCore
import DesignSystem

public struct ReadingRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .reading,
            message: "Bücher mit Seitenziel und kurze Notizen, die später als Wissens-Recap im Feed auftauchen."
        )
    }
}
