import SwiftUI
import DonnaCore
import DesignSystem

struct SettingsView: View {
    @Environment(AppState.self) private var appState

    private var appearance: Binding<AppearanceMode> {
        Binding(get: { appState.appearance }, set: { appState.setAppearance($0) })
    }

    var body: some View {
        Form {
            Section("Darstellung") {
                Picker("Erscheinungsbild", selection: appearance) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                NavigationLink {
                    SidebarEditorView()
                } label: {
                    Label("Reihenfolge und Sichtbarkeit", systemImage: "sidebar.left")
                }
            } header: {
                Text("Seitenleiste")
            }

            Section {
                Label("Persönlichkeit, Gedächtnis und Muster", systemImage: "brain")
                    .foregroundStyle(.secondary)
            } header: {
                Text("Assistent anpassen")
            } footer: {
                Text("Kommt mit Meilenstein 6.")
            }

            Section {
                Label("Alle Daten bleiben lokal auf diesem Gerät.", systemImage: "lock.shield")
            } header: {
                Text("Datenschutz")
            } footer: {
                Text("Export und vollständiges Löschen folgen, sobald Daten gespeichert werden.")
            }

            Section {
                LabeledContent("Version", value: Bundle.main.versionString)
            }
        }
        .navigationTitle(AppModule.settings.title)
    }
}

struct SidebarEditorView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        List {
            Section {
                ForEach(appState.sidebar.order) { module in
                    HStack(spacing: DS.Spacing.m) {
                        ModuleIconView(module: module)
                        Toggle(module.title, isOn: Binding(
                            get: { appState.sidebar.isVisible(module) },
                            set: { visible in appState.updateSidebar { $0.setVisible(module, visible) } }
                        ))
                    }
                }
                .onMove { source, destination in
                    appState.updateSidebar { $0.move(fromOffsets: Array(source), toOffset: destination) }
                }
            } footer: {
                Text("Ziehe Einträge an den Griffen, um die Reihenfolge zu ändern. Ausgeblendete Module behalten ihre Daten.")
            }

            Section {
                Button("Auf Standard zurücksetzen", role: .destructive) {
                    appState.updateSidebar { $0 = .default }
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .navigationTitle("Seitenleiste")
    }
}

private extension Bundle {
    var versionString: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}
