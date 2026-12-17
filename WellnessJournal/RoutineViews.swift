import SwiftUI

struct RoutinesView: View {
    @Environment(RoutineStore.self) private var store
    let onAddRoutine: () -> Void

    private var todaysRoutines: [Routine] { store.routines(on: .now) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Small things, often.")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .foregroundStyle(JournalStyle.text)
                    Text("Your routines, at a pace that feels right.")
                        .font(.system(size: 15))
                        .foregroundStyle(JournalStyle.secondaryText)
                }

                if todaysRoutines.isEmpty {
                    JournalCard {
                        ContentUnavailableView(
                            "No routines yet",
                            systemImage: "leaf",
                            description: Text("Add a ritual that helps you feel like you.")
                        )
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    JournalCard {
                        VStack(spacing: 9) {
                            ForEach(todaysRoutines) { routine in
                                RoutineRow(routine: routine, status: store.status(of: routine, on: .now)) {
                                    store.toggleCompletion(for: routine, on: .now)
                                }
                                if routine.id != todaysRoutines.last?.id {
                                    Divider().overlay(JournalStyle.border)
                                }
                            }
                        }
                    }
                }

                Button(action: onAddRoutine) {
                    Label("Create a routine", systemImage: "plus")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(JournalStyle.sage, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
            .padding(20)
        }
        .background(JournalStyle.background.ignoresSafeArea())
        .navigationTitle("Routines")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AddRoutineView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("wellnessJournal.remindersEnabled") private var globalRemindersEnabled = false
    let onSave: (Routine) -> Void

    @State private var title = ""
    @State private var selectedTime = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: .now) ?? .now
    @State private var selectedSymbol = "sparkles"
    @State private var selectedWeekdays = Set(1...7)
    @State private var remindersEnabled = false
    @State private var reminderError: String?

    private let symbols = ["sparkles", "figure.cooldown", "drop", "wind", "figure.walk", "book", "heart", "cup.and.saucer"]
    private var weekdays: [(Int, String)] {
        let calendar = Calendar.current
        let initials = calendar.veryShortStandaloneWeekdaySymbols
        let firstIndex = calendar.firstWeekday - 1
        return (0..<7).map { offset in
            let weekdayIndex = (firstIndex + offset) % 7
            return (weekdayIndex + 1, initials[weekdayIndex])
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("A gentle nudge toward what matters to you.")
                        .font(.system(size: 15))
                        .foregroundStyle(JournalStyle.secondaryText)
                        .padding(.top, 4)

                    JournalCard {
                        VStack(alignment: .leading, spacing: 12) {
                            fieldLabel("ROUTINE NAME")
                            TextField("e.g. Take a mindful pause", text: $title)
                                .font(.system(size: 16))
                                .textInputAutocapitalization(.sentences)
                                .submitLabel(.done)
                        }
                    }

                    JournalCard {
                        VStack(alignment: .leading, spacing: 14) {
                            fieldLabel("CHOOSE AN ICON")
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                                ForEach(symbols, id: \.self) { symbol in
                                    Button {
                                        selectedSymbol = symbol
                                    } label: {
                                        Image(systemName: symbol)
                                            .font(.system(size: 18))
                                            .foregroundStyle(selectedSymbol == symbol ? JournalStyle.sage : JournalStyle.secondaryText)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 46)
                                            .background(
                                                selectedSymbol == symbol ? JournalStyle.sageTint : JournalStyle.background,
                                                in: RoundedRectangle(cornerRadius: 13)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Choose \(symbol) icon")
                                    .accessibilityAddTraits(selectedSymbol == symbol ? .isSelected : [])
                                }
                            }
                        }
                    }

                    JournalCard {
                        VStack(alignment: .leading, spacing: 12) {
                            fieldLabel("TIME")
                            DatePicker("Reminder time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.compact)
                                .tint(JournalStyle.sage)
                                .foregroundStyle(JournalStyle.text)
                        }
                    }

                    JournalCard {
                        VStack(alignment: .leading, spacing: 14) {
                            fieldLabel("REPEAT")
                            HStack(spacing: 8) {
                                ForEach(weekdays.indices, id: \.self) { index in
                                    let day = weekdays[index].0
                                    let label = weekdays[index].1
                                    let isSelected = selectedWeekdays.contains(day)
                                    Button {
                                        if isSelected {
                                            selectedWeekdays.remove(day)
                                        } else {
                                            selectedWeekdays.insert(day)
                                        }
                                    } label: {
                                        Text(label)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(isSelected ? .white : JournalStyle.secondaryText)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 38)
                                            .background(isSelected ? JournalStyle.sage : JournalStyle.background, in: Circle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("\(weekdayName(day))")
                                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                                }
                            }
                        }
                    }

                    JournalCard {
                        Toggle(isOn: $remindersEnabled) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Gentle reminder")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(JournalStyle.text)
                                Text("A quiet notification at your chosen time.")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JournalStyle.secondaryText)
                            }
                        }
                        .tint(JournalStyle.sage)
                    }
                }
                .padding(20)
            }
            .background(JournalStyle.background.ignoresSafeArea())
            .navigationTitle("New routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(JournalStyle.secondaryText)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveRoutine() }
                        .fontWeight(.semibold)
                        .foregroundStyle(JournalStyle.sage)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedWeekdays.isEmpty)
                }
            }
        }
        .tint(JournalStyle.sage)
        .preferredColorScheme(.light)
        .alert("Couldn’t set up this reminder", isPresented: Binding(
            get: { reminderError != nil },
            set: { if !$0 { reminderError = nil } }
        )) {
            Button("OK", role: .cancel) { reminderError = nil }
        } message: {
            Text(reminderError ?? "The routine wasn’t saved. Please try again.")
        }
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(JournalStyle.secondaryText)
    }

    private func weekdayName(_ number: Int) -> String {
        Calendar.current.weekdaySymbols[number - 1]
    }

    private func saveRoutine() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        let routine = Routine(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            hour: components.hour ?? 9,
            minute: components.minute ?? 0,
            symbol: selectedSymbol,
            weekdays: selectedWeekdays,
            remindersEnabled: remindersEnabled
        )
        if routine.remindersEnabled && globalRemindersEnabled {
            Task {
                do {
                    try await ReminderNotifications.schedule(routine)
                    onSave(routine)
                    dismiss()
                } catch {
                    reminderError = error.localizedDescription
                }
            }
        } else {
            onSave(routine)
            dismiss()
        }
    }
}
