import SwiftUI

struct JournalCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalStyle.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(JournalStyle.border, lineWidth: 1)
            }
            .shadow(color: JournalStyle.text.opacity(0.035), radius: 12, y: 4)
    }
}

struct ProgressRing: View {
    let completed: Int
    let total: Int

    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(JournalStyle.sageTint, lineWidth: 8)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(JournalStyle.sage, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.25), value: progress)
            VStack(spacing: 2) {
                Text("\(completed)/\(total)")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(JournalStyle.text)
                Text("today")
                    .font(.system(size: 11))
                    .foregroundStyle(JournalStyle.secondaryText)
            }
        }
        .frame(width: 76, height: 76)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Daily progress: \(completed) of \(total) routines complete")
    }
}

struct SectionHeading: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(JournalStyle.text)
            Spacer()
            if let detail {
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(JournalStyle.secondaryText)
            }
        }
    }
}

struct RoutineRow: View {
    let routine: Routine
    let status: RoutineStatus
    let action: () -> Void

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: routine.symbol)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(status.color)
                .frame(width: 42, height: 42)
                .background(status.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(routine.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(JournalStyle.text)
                HStack(spacing: 6) {
                    Text(routine.timeLabel)
                    Text("·")
                    Text(status.label)
                        .foregroundStyle(status.color)
                }
                .font(.system(size: 12))
                .foregroundStyle(JournalStyle.secondaryText)
            }

            Spacer(minLength: 4)

            Button(action: action) {
                Image(systemName: status == .completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 25, weight: .regular))
                    .foregroundStyle(status == .completed ? JournalStyle.completed : JournalStyle.border)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(status == .completed ? "Mark \(routine.title) incomplete" : "Mark \(routine.title) complete")
        }
        .padding(.vertical, 3)
    }
}
