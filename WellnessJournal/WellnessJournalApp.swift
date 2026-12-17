import SwiftUI

@main
struct WellnessJournalApp: App {
    @State private var routineStore = RoutineStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(routineStore)
                .preferredColorScheme(.light)
        }
    }
}
