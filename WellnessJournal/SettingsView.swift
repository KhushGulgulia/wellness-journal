import SwiftUI
import UserNotifications

struct SettingsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("A space that feels like yours.")
                        .font(.system(size: 27, weight: .semibold, design: .rounded))
                        .foregroundStyle(JournalStyle.text)
                    Text("Make your journal feel comfortable and supportive.")
                        .font(.system(size: 14))
                        .foregroundStyle(JournalStyle.secondaryText)
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeading(title: "Your experience")
                    JournalCard {
                        NavigationLink {
                            NotificationSettingsView()
                        } label: {
                            settingsRow(
                                icon: "bell.badge",
                                title: "Notifications & reminders",
                                subtitle: "Choose gentle nudges for your routines"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                JournalCard {
                    HStack(spacing: 13) {
                        Image(systemName: "sun.max")
                            .font(.system(size: 17))
                            .foregroundStyle(JournalStyle.sage)
                            .frame(width: 42, height: 42)
                            .background(JournalStyle.sageTint, in: RoundedRectangle(cornerRadius: 14))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("A light, calm space")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(JournalStyle.text)
                            Text("Your journal stays bright and easy on the eyes.")
                                .font(.system(size: 12))
                                .foregroundStyle(JournalStyle.secondaryText)
                        }
                        Spacer()
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(JournalStyle.completed)
                    }
                }

                Text("Made for the small moments that add up.")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(JournalStyle.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .background(JournalStyle.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func settingsRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 17))
                .foregroundStyle(JournalStyle.sage)
                .frame(width: 42, height: 42)
                .background(JournalStyle.sageTint, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(JournalStyle.text)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(JournalStyle.secondaryText)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(JournalStyle.secondaryText.opacity(0.7))
        }
        .contentShape(Rectangle())
    }
}

private struct NotificationSettingsView: View {
    @Environment(RoutineStore.self) private var store
    @AppStorage("wellnessJournal.remindersEnabled") private var remindersEnabled = false
    @State private var permissionDescription = "Checking notification access…"
    @State private var errorMessage: String?

    private var reminderRoutines: [Routine] {
        store.routines.filter(\.remindersEnabled)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("A gentle reminder, only when you want one.")
                    .font(.system(size: 15))
                    .foregroundStyle(JournalStyle.secondaryText)

                JournalCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Toggle(isOn: Binding(
                            get: { remindersEnabled },
                            set: { newValue in
                                remindersEnabled = newValue
                                Task { await updateReminders(enabled: newValue) }
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Routine reminders")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(JournalStyle.text)
                                Text("Allow notifications for routines with reminders turned on.")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JournalStyle.secondaryText)
                            }
                        }
                        .tint(JournalStyle.sage)
                        Divider().overlay(JournalStyle.border)
                        Label(permissionDescription, systemImage: "info.circle")
                            .font(.system(size: 12))
                            .foregroundStyle(JournalStyle.secondaryText)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeading(title: "Routines with reminders", detail: "\(reminderRoutines.count)")
                    if reminderRoutines.isEmpty {
                        JournalCard {
                            Text("You can turn on a reminder while creating a routine.")
                                .font(.system(size: 13))
                                .foregroundStyle(JournalStyle.secondaryText)
                        }
                    } else {
                        JournalCard {
                            VStack(spacing: 10) {
                                ForEach(reminderRoutines) { routine in
                                    HStack(spacing: 12) {
                                        Image(systemName: routine.symbol)
                                            .foregroundStyle(JournalStyle.sage)
                                            .frame(width: 36, height: 36)
                                            .background(JournalStyle.sageTint, in: RoundedRectangle(cornerRadius: 12))
                                        Text(routine.title)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(JournalStyle.text)
                                        Spacer()
                                        Text(routine.timeLabel)
                                            .font(.system(size: 12))
                                            .foregroundStyle(JournalStyle.secondaryText)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(JournalStyle.background.ignoresSafeArea())
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .task { await refreshPermission() }
        .alert("Couldn’t update reminders", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "Please try again.")
        }
    }

    @MainActor
    private func refreshPermission() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        permissionDescription = permissionText(for: settings.authorizationStatus)
        if settings.authorizationStatus == .denied && remindersEnabled {
            remindersEnabled = false
        }
    }

    @MainActor
    private func updateReminders(enabled: Bool) async {
        let center = UNUserNotificationCenter.current()
        do {
            if enabled {
                let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
                guard granted else {
                    remindersEnabled = false
                    permissionDescription = "Notifications are off in iPhone Settings."
                    return
                }
                remindersEnabled = true
                for routine in reminderRoutines {
                    try await ReminderNotifications.schedule(routine, using: center)
                }
                permissionDescription = "Notifications are ready for your selected routines."
            } else {
                remindersEnabled = false
                center.removePendingNotificationRequests(withIdentifiers: reminderRoutines.flatMap(ReminderNotifications.notificationIDs(for:)))
                permissionDescription = "Routine reminders are paused."
            }
        } catch {
            center.removePendingNotificationRequests(withIdentifiers: reminderRoutines.flatMap(ReminderNotifications.notificationIDs(for:)))
            remindersEnabled = false
            errorMessage = error.localizedDescription
            await refreshPermission()
        }
    }

    private func permissionText(for status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized, .provisional, .ephemeral: "Notifications are allowed on this iPhone."
        case .denied: "Notifications are off in iPhone Settings."
        case .notDetermined: "Notifications haven’t been enabled."
        @unknown default: "Notification access is unavailable."
        }
    }

}

enum ReminderNotifications {
    static func schedule(_ routine: Routine, using center: UNUserNotificationCenter = .current()) async throws {
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
                || settings.authorizationStatus == .ephemeral else {
            throw ReminderError.permissionNotGranted
        }

        for weekday in routine.weekdays {
            var components = DateComponents()
            components.weekday = weekday
            components.hour = routine.hour
            components.minute = routine.minute

            let content = UNMutableNotificationContent()
            content.title = routine.title
            content.body = "A little moment for yourself."
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: notificationID(for: routine, weekday: weekday),
                content: content,
                trigger: trigger
            )
            try await center.add(request)
        }
    }

    static func notificationIDs(for routine: Routine) -> [String] {
        routine.weekdays.map { notificationID(for: routine, weekday: $0) }
    }

    private static func notificationID(for routine: Routine, weekday: Int) -> String {
        "wellnessJournal.\(routine.id.uuidString).\(weekday)"
    }
}

private enum ReminderError: LocalizedError {
    case permissionNotGranted

    var errorDescription: String? {
        "Enable notifications in iPhone Settings before saving a routine with reminders."
    }
}
