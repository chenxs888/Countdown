import WidgetKit
import SwiftUI
import UIKit

// MARK: - Entry

struct WidgetEntry: TimelineEntry {
    let date: Date
    let event: Event?
}

// MARK: - Provider

struct WidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> WidgetEntry {
        WidgetEntry(date: Date(), event: Event(title: "在一起的纪念日", date: Date(), categoryID: "love", isCountdown: true))
    }

    func getSnapshot(in context: Context, completion: @escaping (WidgetEntry) -> Void) {
        completion(WidgetEntry(date: Date(), event: featuredEvent()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetEntry>) -> Void) {
        let entry = WidgetEntry(date: Date(), event: featuredEvent())
        let next = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func featuredEvent() -> Event? {
        let events = EventStore.loadEvents()
        return events
            .filter { $0.dayDifference >= 0 }
            .sorted { $0.displayDate < $1.displayDate }
            .first
            ?? events.sorted { $0.displayDate > $1.displayDate }.first
    }
}

// MARK: - Views

struct CountdownWidgetEntryView: View {
    var entry: WidgetProvider.Entry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            switch family {
            case .systemSmall:         smallView
            case .systemMedium:        mediumView
            case .systemLarge:         largeView
            case .accessoryCircular:   circularView
            case .accessoryRectangular: rectangularView
            default:                   mediumView
            }
        }
        .widgetBackground()
    }

    // MARK: 系统小组件

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let e = entry.event {
                Label(e.title, systemImage: e.category.icon)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(e.category.color)
                    .lineLimit(1)
                Spacer(minLength: 2)
                Text("\(e.displayCount)")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundColor(e.category.color)
                    .minimumScaleFactor(0.5)
                Text(e.dayDifference == 0 ? "今天" : (e.isCountdown ? "天" : "天前"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                placeholder("还没有纪念日")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            if let e = entry.event {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(e.category.color.opacity(0.15))
                    Image(systemName: e.category.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(e.category.color)
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 4) {
                    Text(e.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(LunarFormatter.eventDateString(e))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("\(e.displayCount)")
                        .font(.system(size: 40, weight: .heavy, design: .rounded))
                        .foregroundColor(e.category.color)
                    Text(e.dayDifference == 0 ? "今天" : (e.isCountdown ? "天" : "天前"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                placeholder("添加你的第一个纪念日")
            }
        }
        .padding()
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let e = entry.event {
                HStack {
                    Label(e.title, systemImage: e.category.icon)
                        .font(.title3.bold())
                        .foregroundColor(e.category.color)
                        .lineLimit(1)
                    Spacer()
                    Text(e.category.name)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Text("\(e.displayCount)")
                    .font(.system(size: 76, weight: .heavy, design: .rounded))
                    .foregroundColor(e.category.color)
                    .minimumScaleFactor(0.5)
                Text(e.dayDifference == 0 ? e.subtitle : (e.isCountdown ? "还剩 \(e.displayCount) 天" : "已经 \(e.displayCount) 天"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                HStack {
                    Text(LunarFormatter.eventDateString(e))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if e.repeatYearly {
                        Image(systemName: "repeat")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                placeholder("添加你的第一个纪念日")
            }
        }
        .padding()
    }

    // MARK: 锁屏小组件

    private var circularView: some View {
        Group {
            if let e = entry.event {
                Gauge(value: gaugeProgress(e), in: 0...1) {
                    Text("\(e.displayCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(e.category.color)
                } currentValueLabel: {
                    Text("\(e.displayCount)")
                }
                .gaugeStyle(.accessoryCircular)
                .tint(e.category.color)
            } else {
                Image(systemName: "calendar")
                    .font(.title3)
            }
        }
    }

    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let e = entry.event {
                HStack(spacing: 4) {
                    Image(systemName: e.category.icon)
                        .font(.caption)
                        .foregroundColor(e.category.color)
                    Text(e.title)
                        .font(.headline)
                        .lineLimit(1)
                }
                Text("还有 \(e.displayCount) 天")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("添加纪念日")
                    .font(.headline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func gaugeProgress(_ e: Event) -> Double {
        // 简化：距目标越近进度越高（截断到 0.2~1.0）
        let days = max(0, e.dayDifference)
        return min(1.0, max(0.2, 1.0 - Double(days) / 100.0))
    }

    @ViewBuilder
    private func placeholder(_ text: String) -> some View {
        VStack {
            Spacer()
            Image(systemName: "calendar")
                .font(.title2)
                .foregroundStyle(.tertiary)
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 背景兼容（iOS 16 / 17+）

private extension View {
    @ViewBuilder
    func widgetBackground() -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            self.containerBackground(.fill.tertiary, for: .widget)
        } else {
            self.background(Color(.systemBackground))
        }
    }
}

// MARK: - Widget

struct CountdownWidget: Widget {
    let kind = "CountdownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WidgetProvider()) { entry in
            CountdownWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("纪念日")
        .description("显示最近的纪念日或倒数日。")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular,
        ])
    }
}
