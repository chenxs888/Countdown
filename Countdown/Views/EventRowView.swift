import SwiftUI
import UIKit

struct EventRowView: View {
    let event: Event

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(event.category.color.opacity(0.15))
                Image(systemName: event.category.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(event.category.color)
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(event.title)
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                    if event.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                    if event.repeatYearly {
                        Image(systemName: "repeat")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    if event.isLunar {
                        Text("农历")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color(.tertiarySystemFill))
                            .cornerRadius(3)
                    }
                }
                HStack(spacing: 4) {
                    Text(LunarFormatter.eventDateString(event))
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Text(event.category.name)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text("\(event.displayCount)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(event.category.color)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(event.dayDifference == 0 ? "今天" : (event.isCountdown ? "天" : "天前"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
