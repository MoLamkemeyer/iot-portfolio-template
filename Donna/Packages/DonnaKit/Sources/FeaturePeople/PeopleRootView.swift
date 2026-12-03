import SwiftUI
import DonnaCore
import DesignSystem

public struct PeopleRootView: View {
    public init() {}

    public var body: some View {
        ModulePlaceholderView(
            module: .people,
            message: "Die Menschen, die dir wichtig sind. Donna erinnert dich, wenn ein Anruf überfällig ist."
        )
    }
}
