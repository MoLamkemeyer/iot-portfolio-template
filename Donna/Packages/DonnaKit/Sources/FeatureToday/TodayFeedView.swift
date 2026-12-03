import SwiftUI
import DonnaCore
import DesignSystem

/// Heute-Feed: Story-Leiste oben, darunter Karten wie in einem Social-Media-Feed.
/// In Meilenstein 1 noch ohne Daten.
public struct TodayFeedView: View {
    @Environment(\.donnaQuickInput) private var quickInput

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                StoryBarView(areas: LifeAreaPreset.defaults)

                VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                    Text(Greeting.forHour(Calendar.current.component(.hour, from: .now)))
                        .font(.title2.weight(.bold))
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, DS.Spacing.m)
                .accessibilityElement(children: .combine)

                EmptyStateView(
                    systemImage: "sun.max",
                    accent: .orange,
                    title: "Dein Tag ist noch leer",
                    message: "Hier erscheinen bald deine Top 3, Termine, Erinnerungen und Bilder aus deinem Vision Board.",
                    actionTitle: "Etwas hinzufügen",
                    action: { quickInput() }
                )
                .donnaCard()
                .padding(.horizontal, DS.Spacing.m)
            }
            .padding(.vertical, DS.Spacing.m)
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(MainTab.today.title)
    }
}
