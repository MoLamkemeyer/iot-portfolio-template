import SwiftUI
import DonnaCore
import DesignSystem

public struct FoodRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .food,
            message: "Jeden Tag drei Rezeptvorschläge, eine Einkaufsliste und ein Kochmodus mit Sprachsteuerung."
        )
    }
}
