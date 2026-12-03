import SwiftUI
import DonnaCore
import DesignSystem

public struct LeisureRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .leisure,
            message: "Plane Tennis, Padel oder einen Abend mit Freunden. Donna erinnert dich, wenn Freizeit zu kurz kommt."
        )
    }
}
