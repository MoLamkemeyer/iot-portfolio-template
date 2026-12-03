import SwiftUI
import DonnaCore
import FeatureToday
import FeatureVision
import FeatureCalendar
import FeatureNotes
import FeatureTasks
import FeatureFitness
import FeatureFood
import FeatureLeisure
import FeaturePeople
import FeatureReading
import FeatureFocus

/// Einziger Ort, an dem Ziele auf Feature-Screens abgebildet werden.
/// Neues Modul: Fall in AppModule ergaenzen, hier einen Screen zuordnen.
struct DestinationView: View {
    let destination: Destination

    var body: some View {
        switch destination {
        case .tab(let tab):
            switch tab {
            case .today: TodayFeedView()
            case .vision: VisionRootView()
            case .calendar: CalendarRootView()
            case .profile: ProfileRootView()
            }
        case .module(let module):
            switch module {
            case .notes: NotesRootView()
            case .tasks: TasksRootView()
            case .reminders: RemindersRootView()
            case .calendar: CalendarRootView()
            case .fitness: FitnessRootView()
            case .food: FoodRootView()
            case .leisure: LeisureRootView()
            case .people: PeopleRootView()
            case .reading: ReadingRootView()
            case .focus: FocusRootView()
            case .settings: SettingsView()
            }
        }
    }
}
