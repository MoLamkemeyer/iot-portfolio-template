import SwiftUI
import DonnaCore
import DesignSystem

@main
struct DonnaApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(\.donnaQuickInput, QuickInputAction { [appState] in
                    appState.isQuickInputPresented = true
                })
                .preferredColorScheme(appState.appearance.colorScheme)
        }
    }
}

/// iPhone (kompakt): eigene Tab-Leiste + aufklappbare Seitenleiste.
/// iPad (regulaer): NavigationSplitView mit dauerhaft sichtbarer Seitenleiste.
struct RootView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState
        Group {
            if sizeClass == .regular {
                PadRootView()
            } else {
                PhoneRootView()
            }
        }
        .sheet(isPresented: $appState.isQuickInputPresented) { QuickInputSheet() }
        .sheet(isPresented: $appState.isVoiceInputPresented) { VoiceInputSheet() }
    }
}
