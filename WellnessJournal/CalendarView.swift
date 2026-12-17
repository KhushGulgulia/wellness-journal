import SwiftUI

struct JournalCalendarView: View {
    @Environment(RoutineStore.self) private var store
    @State private var displayedMonth = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private var weekdayInitials: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let firstIndex = calendar.firstWeekday - 1
        return Array(symbols[firstIndex...]) + Array(symbols[..<firstIndex])
    }

    private var daysInMonth: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.dateInterval(of: .month, for: displayedMonth)?.start
        else { return [] }

        let weekday = calendar.component(.weekday, from: firstDay)
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        let blanks = Array<Date?>(repeating: nil, count: offset)
        let days = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: firstDay) }
        return blanks + days.map { Optional($0) }
    }

    private var selectedRoutines: [Routine] {
        store.routines(on: selectedDate)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Your days, gently.")
                        .font(.system(size: 27, weight: .semibold, design: .rounded))
                        .foregroundStyle(JournalStyle.text)
                    Text("A little reflection on the rhythm you’re building.")
                        .font(.system(size: 14))
                        .foregroundStyle(JournalStyle.secondaryText)
                }

                JournalCard {
                    VStack(spacing: 18) {
                        monthHeader
                        LazyVGrid(columns: columns, spacing: 9) {
                            ForEach(weekdayInitials.indices, id: \.self) { index in
                                Text(weekdayInitials[index])
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(JournalStyle.secondaryText)
                                    .frame(maxWidth: .infinity)
                            }
                            ForEach(daysInMonth.indices, id: \.self) { index in
                                if let date = daysInMonth[index] {
                                    dayCell(date)
                                } else {
                                    Color.clear.frame(height: 40)
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 11) {
                    SectionHeading(
                        title: selectedDate.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                        detail: "\(selectedRoutines.count) \(selectedRoutines.count == 1 ? "routine" : "routines")"
                    )

                    if selectedRoutines.isEmpty {
                        JournalCard {
                            Text("A little open space in your day.")
                                .font(.system(size: 14))
                                .foregroundStyle(JournalStyle.secondaryText)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 8)
                        }
                    } else {
                        JournalCard {
                            VStack(spacing: 8) {
                                ForEach(selectedRoutines) { routine in
                                    RoutineRow(routine: routine, status: store.status(of: routine, on: selectedDate)) {
                                        store.toggleCompletion(for: routine, on: selectedDate)
                                    }
                                    if routine.id != selectedRoutines.last?.id {
                                        Divider().overlay(JournalStyle.border)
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
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var monthHeader: some View {
        HStack {
            Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(JournalStyle.text)
            Spacer()
            monthButton("chevron.left", step: -1)
            monthButton("chevron.right", step: 1)
        }
    }

    private func monthButton(_ symbol: String, step: Int) -> some View {
        Button {
            if let nextMonth = calendar.date(byAdding: .month, value: step, to: displayedMonth) {
                displayedMonth = nextMonth
                if !calendar.isDate(selectedDate, equalTo: nextMonth, toGranularity: .month) {
                    selectedDate = calendar.startOfDay(for: nextMonth)
                }
            }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(JournalStyle.sage)
                .frame(width: 34, height: 34)
                .background(JournalStyle.sageTint.opacity(0.6), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(step < 0 ? "Previous month" : "Next month")
    }

    private func dayCell(_ date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(date)
        let hasRoutines = !store.routines(on: date).isEmpty

        return Button {
            selectedDate = calendar.startOfDay(for: date)
        } label: {
            VStack(spacing: 3) {
                Text(date.formatted(.dateTime.day()))
                    .font(.system(size: 13, weight: isSelected || isToday ? .semibold : .regular))
                    .foregroundStyle(isSelected ? .white : JournalStyle.text)
                Circle()
                    .fill(isSelected ? Color.white.opacity(hasRoutines ? 0.9 : 0) : (hasRoutines ? JournalStyle.sage : .clear))
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(isSelected ? JournalStyle.sage : (isToday ? JournalStyle.sageTint : .clear), in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
