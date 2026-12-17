import Foundation
import Observation
import SwiftUI

enum JournalStyle {
    static let background = Color(hex: 0xF8F9FB)
    static let card = Color(hex: 0xFFFFFF)
    static let sage = Color(hex: 0x6C8F83)
    static let sageTint = Color(hex: 0xDCEAE3)
    static let text = Color(hex: 0x26332F)
    static let secondaryText = Color(hex: 0x858D89)
    static let completed = Color(hex: 0x4C9675)
    static let missed = Color(hex: 0xD97777)
    static let pending = Color(hex: 0xD5A64A)
    static let border = Color(hex: 0xE9EDEB)
}

struct Routine: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var hour: Int
    var minute: Int
    var symbol: String
    var weekdays: Set<Int>
    var remindersEnabled: Bool
    var completedDates: Set<String>

    init(
        id: UUID = UUID(),
        title: String,
        hour: Int,
        minute: Int,
        symbol: String,
        weekdays: Set<Int> = Set(1...7),
        remindersEnabled: Bool = false,
        completedDates: Set<String> = []
    ) {
        self.id = id
        self.title = title
        self.hour = hour
        self.minute = minute
        self.symbol = symbol
        self.weekdays = weekdays
        self.remindersEnabled = remindersEnabled
        self.completedDates = completedDates
    }

    var timeLabel: String {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let date = Calendar.current.date(from: components) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}

enum RoutineStatus: Equatable {
    case completed
    case missed
    case upcoming

    var label: String {
        switch self {
        case .completed: "Completed"
        case .missed: "Missed"
        case .upcoming: "Upcoming"
        }
    }

    var color: Color {
        switch self {
        case .completed: JournalStyle.completed
        case .missed: JournalStyle.missed
        case .upcoming: JournalStyle.pending
        }
    }
}

@Observable
final class RoutineStore {
    private(set) var routines: [Routine]
    private let storageKey = "wellnessJournal.routines"
    private let dayKeyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([Routine].self, from: data) {
            routines = saved
        } else {
            routines = Self.sampleRoutines()
            persist()
        }
    }

    func routines(on date: Date) -> [Routine] {
        let weekday = Calendar.current.component(.weekday, from: date)
        return routines
            .filter { $0.weekdays.contains(weekday) }
            .sorted {
                ($0.hour, $0.minute, $0.title) < ($1.hour, $1.minute, $1.title)
            }
    }

    func status(of routine: Routine, on date: Date) -> RoutineStatus {
        if routine.completedDates.contains(dayKey(for: date)) {
            return .completed
        }

        let calendar = Calendar.current
        let startOfSelectedDay = calendar.startOfDay(for: date)
        let startOfToday = calendar.startOfDay(for: .now)
        if startOfSelectedDay < startOfToday {
            return .missed
        }
        if calendar.isDateInToday(date),
           let dueDate = calendar.date(
               bySettingHour: routine.hour,
               minute: routine.minute,
               second: 0,
               of: date
           ),
           dueDate < .now {
            return .missed
        }
        return .upcoming
    }

    func toggleCompletion(for routine: Routine, on date: Date) {
        guard let index = routines.firstIndex(where: { $0.id == routine.id }) else { return }
        let key = dayKey(for: date)
        if routines[index].completedDates.contains(key) {
            routines[index].completedDates.remove(key)
        } else {
            routines[index].completedDates.insert(key)
        }
        persist()
    }

    func add(_ routine: Routine) {
        routines.append(routine)
        persist()
    }

    func setReminder(_ enabled: Bool, for routine: Routine) {
        guard let index = routines.firstIndex(where: { $0.id == routine.id }) else { return }
        routines[index].remindersEnabled = enabled
        persist()
    }

    private func dayKey(for date: Date) -> String {
        dayKeyFormatter.string(from: date)
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(routines)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            assertionFailure("Could not save routines: \(error.localizedDescription)")
        }
    }

    private static func sampleRoutines() -> [Routine] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayKey = formatter.string(from: .now)

        return [
            Routine(title: "Morning stretch", hour: 7, minute: 30, symbol: "figure.cooldown", completedDates: [todayKey]),
            Routine(title: "A glass of water", hour: 8, minute: 15, symbol: "drop"),
            Routine(title: "A mindful pause", hour: 12, minute: 30, symbol: "wind"),
            Routine(title: "Evening walk", hour: 18, minute: 0, symbol: "figure.walk")
        ]
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
