import SwiftUI
import EventKit
import Combine
import Observation
import DonnaCore
import DesignSystem

/// Liest Apple-Kalender ueber EventKit. Google-, Outlook- oder iCloud-Kalender,
/// die unter iOS-Einstellungen > Kalender > Accounts eingebunden sind, kommen
/// automatisch mit. Schreiben (eigene Termine, Vorbereitung) folgt in Meilenstein 4.
@MainActor
@Observable
final class CalendarService {
    enum State: Equatable {
        case notDetermined, denied, loading, loaded
    }

    private(set) var state: State = .notDetermined
    private(set) var entries: [CalendarEntry] = []
    @ObservationIgnored private let store = EKEventStore()

    init() {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess, .authorized: state = .loading
        case .denied, .restricted, .writeOnly: state = .denied
        default: state = .notDetermined
        }
    }

    func requestAccess() async {
        do {
            let granted = try await store.requestFullAccessToEvents()
            state = granted ? .loading : .denied
            if granted { load() }
        } catch {
            state = .denied
        }
    }

    func load(days: Int = 14) {
        guard state != .denied, state != .notDetermined else { return }
        let start = Calendar.current.startOfDay(for: .now)
        guard let end = Calendar.current.date(byAdding: .day, value: days, to: start) else { return }
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        entries = store.events(matching: predicate)
            .sorted { $0.startDate < $1.startDate }
            .map { event in
                CalendarEntry(
                    id: event.eventIdentifier ?? UUID().uuidString,
                    title: event.title ?? "Ohne Titel",
                    start: event.startDate,
                    end: event.endDate,
                    isAllDay: event.isAllDay
                )
            }
        state = .loaded
    }
}

public struct CalendarRootView: View {
    @State private var service = CalendarService()
    @Environment(\.scenePhase) private var scenePhase

    public init() {}

    public var body: some View {
        Group {
            switch service.state {
            case .notDetermined:
                ScrollView {
                    EmptyStateView(
                        systemImage: "calendar",
                        accent: .red,
                        title: "Kalender verbinden",
                        message: "Donna liest deine Termine, um Vorbereitung zu planen und Überschneidungen zu erkennen. Die Daten bleiben auf dem Gerät.",
                        actionTitle: "Zugriff erlauben",
                        action: { Task { await service.requestAccess() } }
                    )
                    .padding(.top, DS.Spacing.xl)
                }
            case .denied:
                ScrollView {
                    EmptyStateView(
                        systemImage: "calendar.badge.exclamationmark",
                        accent: .red,
                        title: "Kein Kalenderzugriff",
                        message: "Erlaube den Zugriff in den iOS-Einstellungen unter Datenschutz, Kalender, Donna.",
                        actionTitle: "Einstellungen öffnen",
                        action: openSettings
                    )
                    .padding(.top, DS.Spacing.xl)
                }
            case .loading:
                ProgressView("Termine werden geladen …")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .loaded:
                eventList
            }
        }
        .background(DS.Colors.screenBackground)
        .navigationTitle(MainTab.calendar.title)
        .task { service.load() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { service.load() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .EKEventStoreChanged)) { _ in
            service.load()
        }
    }

    private var eventList: some View {
        let byDay = Dictionary(grouping: service.entries) { Calendar.current.startOfDay(for: $0.start) }
        let days = byDay.keys.sorted()
        return List {
            if days.isEmpty {
                Text("In den nächsten 14 Tagen ist dein Kalender frei.")
                    .foregroundStyle(.secondary)
            }
            ForEach(days, id: \.self) { day in
                let entries = byDay[day] ?? []
                let conflicts = ConflictDetector.conflicts(in: entries)
                Section(dayTitle(day)) {
                    ForEach(entries) { entry in
                        EventRow(entry: entry, warning: conflicts.first { $0.later.id == entry.id }?.message)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable { service.load() }
    }

    private func dayTitle(_ day: Date) -> String {
        if Calendar.current.isDateInToday(day) { return "Heute" }
        if Calendar.current.isDateInTomorrow(day) { return "Morgen" }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

private struct EventRow: View {
    let entry: CalendarEntry
    let warning: String?

    var body: some View {
        HStack(alignment: .top, spacing: DS.Spacing.m) {
            VStack(alignment: .leading, spacing: 2) {
                if entry.isAllDay {
                    Text("ganztags").font(.subheadline.weight(.semibold))
                } else {
                    Text(entry.start, format: .dateTime.hour().minute()).font(.subheadline.weight(.semibold))
                    Text(entry.end, format: .dateTime.hour().minute()).font(.caption).foregroundStyle(.secondary)
                }
            }
            .frame(width: 64, alignment: .leading)
            .monospacedDigit()

            RoundedRectangle(cornerRadius: 2).fill(.red).frame(width: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title)
                if let warning {
                    Label(warning, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}
