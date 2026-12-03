import SwiftUI
import DonnaCore
import DesignSystem

/// Vision Board. Inhalt ab Meilenstein 3.
public struct VisionRootView: View {
    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: DS.Spacing.l) {
                StoryBarView(areas: LifeAreaPreset.defaults)
                EmptyStateView(
                    systemImage: "sparkles",
                    accent: .purple,
                    title: "Dein Vision Board",
                    message: "Füge Bilder für deine Lebensbereiche hinzu und verknüpfe sie mit Zielen. Donna zerlegt sie in Etappen und Tagesaufgaben."
                )
                .donnaCard()
                .padding(.horizontal, DS.Spacing.m)
            }
            .padding(.vertical, DS.Spacing.m)
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(MainTab.vision.title)
    }
}

/// Profil als "beste Version von mir": Vision-Raster wie ein Instagram-Profil.
public struct ProfileRootView: View {
    public init() {}

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    public var body: some View {
        ScrollView {
            VStack(spacing: DS.Spacing.l) {
                VStack(spacing: DS.Spacing.s) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 84))
                        .foregroundStyle(Color.accentColor.gradient)
                        .accessibilityHidden(true)
                    Text("Beste Version von mir")
                        .font(.title3.weight(.semibold))
                    Text("Streaks, Lebensrad und erreichte Etappen erscheinen hier, sobald du loslegst.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, DS.Spacing.l)
                }
                .padding(.top, DS.Spacing.m)

                LazyVGrid(columns: columns, spacing: 2) {
                    ForEach(LifeAreaPreset.defaults.prefix(6)) { area in
                        Rectangle()
                            .fill(area.accent.color.opacity(0.15))
                            .aspectRatio(1, contentMode: .fit)
                            .overlay {
                                Image(systemName: area.systemImage)
                                    .font(.title2)
                                    .foregroundStyle(area.accent.color)
                            }
                            .accessibilityLabel("\(area.name), noch kein Bild")
                    }
                }
            }
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(MainTab.profile.title)
    }
}
