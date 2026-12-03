import SwiftUI
import DonnaCore
import DesignSystem

struct SidebarRow: View {
    let module: AppModule

    var body: some View {
        Label {
            Text(module.title)
        } icon: {
            ModuleIconView(module: module)
        }
    }
}

/// Seitenleiste als Schublade auf dem iPhone.
struct PhoneSidebarView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Donna")
                    .font(.largeTitle.weight(.bold))
                Text("Dein persönlicher Assistent")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, DS.Spacing.m)
            .padding(.top, DS.Spacing.l)
            .padding(.bottom, DS.Spacing.m)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            ScrollView {
                VStack(spacing: 2) {
                    ForEach(appState.sidebar.visibleModules) { module in
                        row(module)
                    }
                }
                .padding(.horizontal, DS.Spacing.s)
            }

            Divider()
            row(.settings)
                .padding(.horizontal, DS.Spacing.s)
                .padding(.vertical, DS.Spacing.s)
        }
    }

    private func row(_ module: AppModule) -> some View {
        let isSelected = appState.destination == Destination.module(module).normalized
        return Button {
            appState.open(module)
        } label: {
            SidebarRow(module: module)
                .font(.body.weight(isSelected ? .semibold : .regular))
                .frame(maxWidth: .infinity, minHeight: DS.minTouchTarget, alignment: .leading)
                .padding(.horizontal, DS.Spacing.s)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isSelected ? Color.accentColor.opacity(0.12) : Color.clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// iPad: Seitenleiste dauerhaft sichtbar, Inhalt in der Mitte, Detail rechts.
struct PadRootView: View {
    @Environment(AppState.self) private var appState
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    private var selection: Binding<Destination?> {
        Binding(
            get: { appState.destination },
            set: { newValue in
                if let newValue { appState.navigate(to: newValue) }
            }
        )
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            List(selection: selection) {
                Section {
                    ForEach(MainTab.allCases) { tab in
                        Label(tab.title, systemImage: tab.systemImage)
                            .tag(Destination.tab(tab))
                    }
                }
                Section("Module") {
                    // Kalender steht schon oben als Tab.
                    ForEach(appState.sidebar.visibleModules.filter { $0 != .calendar }) { module in
                        SidebarRow(module: module)
                            .tag(Destination.module(module))
                    }
                }
                Section {
                    SidebarRow(module: .settings)
                        .tag(Destination.module(.settings))
                }
            }
            .navigationTitle("Donna")
        } content: {
            DestinationView(destination: appState.destination)
                .id(appState.destination)
        } detail: {
            EmptyStateView(
                systemImage: "rectangle.on.rectangle",
                title: "Nichts ausgewählt",
                message: "Wähle links eine Karte oder einen Eintrag, um Details zu sehen."
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DS.Colors.screenBackground)
        }
        .overlay(alignment: .bottomTrailing) {
            MicButton(size: 68)
                .padding(DS.Spacing.l)
        }
    }
}
