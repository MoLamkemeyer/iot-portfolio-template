import SwiftUI
import DonnaCore

/// Farbiges Quadrat mit SF-Symbol, z. B. in der Seitenleiste.
public struct ModuleIconView: View {
    private let systemImage: String
    private let accent: AccentToken
    private let size: CGFloat

    public init(systemImage: String, accent: AccentToken, size: CGFloat = 30) {
        self.systemImage = systemImage
        self.accent = accent
        self.size = size
    }

    public init(module: AppModule, size: CGFloat = 30) {
        self.init(systemImage: module.systemImage, accent: module.accent, size: size)
    }

    public var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                    .fill(accent.color.gradient)
            )
            .accessibilityHidden(true)
    }
}

/// Freundlicher leerer Zustand mit einer klaren Aktion.
public struct EmptyStateView: View {
    private let systemImage: String
    private let accent: AccentToken
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let action: (() -> Void)?

    public init(
        systemImage: String,
        accent: AccentToken = .indigo,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.accent = accent
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: DS.Spacing.m) {
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .regular))
                .foregroundStyle(accent.color)
                .accessibilityHidden(true)
            VStack(spacing: DS.Spacing.s) {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(accent.color)
            }
        }
        .padding(DS.Spacing.l)
        .frame(maxWidth: 420)
        .frame(maxWidth: .infinity)
    }
}

/// Bildschirmfuellender Platzhalter fuer ein Modul, das in einem spaeteren
/// Meilenstein Inhalt bekommt.
public struct ModulePlaceholderView: View {
    @Environment(\.donnaQuickInput) private var quickInput
    private let module: AppModule
    private let message: String
    private let actionTitle: String?

    public init(module: AppModule, message: String, actionTitle: String? = nil) {
        self.module = module
        self.message = message
        self.actionTitle = actionTitle
    }

    public var body: some View {
        ScrollView {
            EmptyStateView(
                systemImage: module.systemImage,
                accent: module.accent,
                title: module.title,
                message: message,
                actionTitle: actionTitle,
                action: actionTitle == nil ? nil : { quickInput() }
            )
            .padding(.top, DS.Spacing.xl)
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(module.title)
    }
}

/// Runder Story-Kreis wie bei Instagram. Der farbige Ring zeigt, ob der
/// Bereich diese Woche Aufmerksamkeit bekommen hat.
public struct StoryCircleView: View {
    private let area: LifeAreaPreset
    private let isActive: Bool

    public init(area: LifeAreaPreset, isActive: Bool) {
        self.area = area
        self.isActive = isActive
    }

    public var body: some View {
        VStack(spacing: DS.Spacing.xs) {
            ZStack {
                Circle()
                    .strokeBorder(
                        isActive ? AnyShapeStyle(area.accent.color.gradient) : AnyShapeStyle(Color.secondary.opacity(0.3)),
                        lineWidth: 3
                    )
                Circle()
                    .fill(area.accent.color.opacity(0.15))
                    .padding(6)
                Image(systemName: area.systemImage)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(area.accent.color)
            }
            .frame(width: 68, height: 68)
            Text(area.name)
                .font(.caption)
                .lineLimit(1)
                .foregroundStyle(.primary)
        }
        .frame(width: 76)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(area.name)
        .accessibilityValue(isActive ? "diese Woche aktiv" : "diese Woche noch offen")
    }
}

public struct StoryBarView: View {
    private let areas: [LifeAreaPreset]
    private let activeIDs: Set<String>

    public init(areas: [LifeAreaPreset], activeIDs: Set<String> = []) {
        self.areas = areas
        self.activeIDs = activeIDs
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.Spacing.s) {
                ForEach(areas) { area in
                    StoryCircleView(area: area, isActive: activeIDs.contains(area.id))
                }
            }
            .padding(.horizontal, DS.Spacing.m)
        }
    }
}
