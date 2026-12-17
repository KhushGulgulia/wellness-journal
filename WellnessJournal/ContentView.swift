import SwiftUI

private enum JournalTab: Hashable {
    case today, routines, calendar, settings
}

struct ContentView: View {
    @Environment(RoutineStore.self) private var store
    @State private var selectedTab: JournalTab = .today
    @State private var showingAddRoutine = false

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                DashboardView(onAddRoutine: { showingAddRoutine = true })
            }
            .tabItem { Label("Today", systemImage: "sun.max") }
            .tag(JournalTab.today)

            NavigationStack {
                RoutinesView(onAddRoutine: { showingAddRoutine = true })
            }
            .tabItem { Label("Routines", systemImage: "leaf") }
            .tag(JournalTab.routines)

            NavigationStack {
                JournalCalendarView()
            }
            .tabItem { Label("Calendar", systemImage: "calendar") }
            .tag(JournalTab.calendar)

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "slider.horizontal.3") }
            .tag(JournalTab.settings)
        }
        .tint(JournalStyle.sage)
        .sheet(isPresented: $showingAddRoutine) {
            AddRoutineView { routine in
                store.add(routine)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .preferredColorScheme(.light)
        }
        .preferredColorScheme(.light)
    }
}

private struct DashboardView: View {
    @Environment(RoutineStore.self) private var store
    let onAddRoutine: () -> Void
    private let today = Date.now

    private var todayRoutines: [Routine] { store.routines(on: today) }
    private var completedCount: Int {
        todayRoutines.filter { store.status(of: $0, on: today) == .completed }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                greeting
                progressCard
                routineSection(title: "Coming up", status: .upcoming)
                routineSection(title: "Completed", status: .completed)
                routineSection(title: "Missed", status: .missed)
                addRoutineButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .background(JournalStyle.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(JournalStyle.secondaryText)
            Text(greetingText)
                .font(.system(size: 30, weight: .semibold, design: .rounded))
                .foregroundStyle(JournalStyle.text)
            Text("Make a little room for yourself today.")
                .font(.system(size: 15))
                .foregroundStyle(JournalStyle.secondaryText)
        }
        .padding(.top, 8)
        .accessibilityElement(children: .combine)
    }

    private var greetingText: String {
        switch Calendar.current.component(.hour, from: .now) {
        case 0..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }

    private var progressCard: some View {
        JournalCard {
            HStack(spacing: 18) {
                ProgressRing(completed: completedCount, total: todayRoutines.count)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your daily rhythm")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(JournalStyle.text)
                    Text(progressMessage)
                        .font(.system(size: 13))
                        .foregroundStyle(JournalStyle.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var progressMessage: String {
        if todayRoutines.isEmpty { return "Add a small ritual to begin." }
        if completedCount == todayRoutines.count { return "You showed up for yourself today." }
        return "\(todayRoutines.count - completedCount) gentle steps left for today."
    }

    @ViewBuilder
    private func routineSection(title: String, status: RoutineStatus) -> some View {
        let items = todayRoutines.filter { store.status(of: $0, on: today) == status }
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeading(title: title, detail: "\(items.count)")
                JournalCard {
                    VStack(spacing: 8) {
                        ForEach(items) { routine in
                            RoutineRow(routine: routine, status: status) {
                                store.toggleCompletion(for: routine, on: today)
                            }
                            if routine.id != items.last?.id {
                                Divider().overlay(JournalStyle.border)
                            }
                        }
                    }
                }
            }
        }
    }

    private var addRoutineButton: some View {
        Button(action: onAddRoutine) {
            Label("Add a routine", systemImage: "plus")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(JournalStyle.sage)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(JournalStyle.sageTint.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
