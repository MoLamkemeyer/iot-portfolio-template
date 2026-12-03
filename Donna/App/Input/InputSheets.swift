import SwiftUI
import DonnaCore
import DesignSystem

/// Schnelleingabe per Text. Ab Meilenstein 2 wird der Text ausgewertet und
/// als Aufgabe, Notiz oder Erinnerung gespeichert.
struct QuickInputSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var isFocused: Bool

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: DS.Spacing.m) {
                TextField("z. B. „Morgen 18 Uhr Blumen für Mama“", text: $text, axis: .vertical)
                    .lineLimit(3...8)
                    .focused($isFocused)
                    .padding(DS.Spacing.m)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(DS.Colors.cardBackground)
                    )
                Text("Vorschau: Ab Meilenstein 2 erkennt Donna, ob das eine Aufgabe, Notiz oder Erinnerung ist, und speichert sie.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            .padding(DS.Spacing.m)
            .background(DS.Colors.screenBackground)
            .navigationTitle("Schnelleingabe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                        .disabled(trimmed.isEmpty)
                }
            }
            .onAppear { isFocused = true }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Spracheingabe. Spracherkennung, Befehle und Vorlesen folgen in Meilenstein 5.
struct VoiceInputSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: DS.Spacing.l) {
                Spacer()
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 96))
                    .foregroundStyle(Color.accentColor.gradient)
                    .symbolEffect(.pulse)
                    .accessibilityHidden(true)
                Text("Sag einfach, was du brauchst")
                    .font(.title3.weight(.semibold))
                Text("„Donna, was steht heute an?“\n„Donna, notiere: Idee für Padel-Turnier“")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Text("Die Spracherkennung wird in Meilenstein 5 aktiviert.")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
                Spacer()
            }
            .padding(DS.Spacing.l)
            .frame(maxWidth: .infinity)
            .navigationTitle("Spracheingabe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
