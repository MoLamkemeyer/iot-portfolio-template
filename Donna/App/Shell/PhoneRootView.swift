import SwiftUI
import DonnaCore
import DesignSystem

struct PhoneRootView: View {
    @Environment(AppState.self) private var appState
    @State private var drawerDrag: CGFloat = 0

    private let drawerWidth: CGFloat = 304

    var body: some View {
        ZStack(alignment: .leading) {
            NavigationStack {
                DestinationView(destination: appState.destination)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                appState.isSidebarOpen = true
                            } label: {
                                Image(systemName: "sidebar.left")
                            }
                            .accessibilityLabel("Seitenleiste öffnen")
                        }
                    }
            }
            // Jeder Bereich startet mit einem frischen Navigations-Stapel.
            .id(appState.destination)
            .safeAreaInset(edge: .bottom, spacing: 0) { BottomBar() }

            if !appState.isSidebarOpen {
                edgeSwipeArea
            }

            if appState.isSidebarOpen {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture { appState.isSidebarOpen = false }
                    .accessibilityLabel("Seitenleiste schließen")
                    .accessibilityAddTraits(.isButton)
                    .transition(.opacity)

                PhoneSidebarView()
                    .frame(width: drawerWidth)
                    .frame(maxHeight: .infinity)
                    .background(Color(.systemBackground).ignoresSafeArea())
                    .offset(x: min(0, drawerDrag))
                    .gesture(
                        DragGesture()
                            .onChanged { drawerDrag = $0.translation.width }
                            .onEnded { value in
                                if value.translation.width < -80 || value.predictedEndTranslation.width < -160 {
                                    appState.isSidebarOpen = false
                                }
                                drawerDrag = 0
                            }
                    )
                    .transition(.move(edge: .leading))
                    .zIndex(1)
            }
        }
        .animation(.snappy, value: appState.isSidebarOpen)
        .animation(.interactiveSpring(), value: drawerDrag)
    }

    /// Schmaler Streifen am linken Rand: nach rechts wischen oeffnet die Seitenleiste.
    /// Oben ausgespart, damit Navigationsleiste und Zurueck-Button bedienbar bleiben.
    private var edgeSwipeArea: some View {
        Color.clear
            .frame(width: 16)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .padding(.top, 110)
            .gesture(
                DragGesture(minimumDistance: 12)
                    .onEnded { value in
                        if value.translation.width > 50 {
                            appState.isSidebarOpen = true
                        }
                    }
            )
            .accessibilityHidden(true)
    }
}

/// Untere Leiste: 4 Tabs und in der Mitte der grosse Mikrofon-Button.
struct BottomBar: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            tabButton(.today)
            tabButton(.vision)
            MicButton()
                .offset(y: -12)
                .frame(maxWidth: .infinity)
            tabButton(.calendar)
            tabButton(.profile)
        }
        .padding(.horizontal, DS.Spacing.s)
        .padding(.top, 6)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }

    private func tabButton(_ tab: MainTab) -> some View {
        let isSelected = appState.destination == .tab(tab)
        return Button {
            appState.select(tab)
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .symbolVariant(isSelected ? .fill : .none)
                    .font(.system(size: 20, weight: .semibold))
                Text(tab.title)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity, minHeight: DS.minTouchTarget)
            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// Kurz tippen = Schnelleingabe (Text), lange druecken = Spracheingabe.
struct MicButton: View {
    @Environment(AppState.self) private var appState
    var size: CGFloat = 64

    var body: some View {
        Image(systemName: "mic.fill")
            .font(.system(size: size * 0.38, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(Color.accentColor.gradient))
            .shadow(color: Color.accentColor.opacity(0.35), radius: 10, x: 0, y: 4)
            .contentShape(Circle())
            .onTapGesture { appState.isQuickInputPresented = true }
            .onLongPressGesture(minimumDuration: 0.4) { appState.isVoiceInputPresented = true }
            .sensoryFeedback(.impact(weight: .medium), trigger: appState.isVoiceInputPresented)
            .accessibilityElement()
            .accessibilityLabel("Eingabe")
            .accessibilityHint("Doppeltippen für Texteingabe. Für Spracheingabe die Aktion Spracheingabe wählen.")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { appState.isQuickInputPresented = true }
            .accessibilityAction(named: "Spracheingabe") { appState.isVoiceInputPresented = true }
    }
}
