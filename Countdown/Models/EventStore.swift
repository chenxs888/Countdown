import Foundation
import SwiftUI

/// App 与 Widget 共享的数据层。
/// 通过 App Group 的 UserDefaults 共享；App Group 不可用时回退到本地存储（App 可用，Widget 读不到）。
final class EventStore: ObservableObject {
    static let appGroupID = "group.com.dsh.countdown"
    static let eventsKey = "events_v1"

    @Published var events: [Event] = [] {
        didSet { persist() }
    }

    private var defaults: UserDefaults {
        UserDefaults(suiteName: Self.appGroupID) ?? .standard
    }

    init() {
        load()
    }

    // MARK: - 读写

    func load() {
        guard let data = defaults.data(forKey: Self.eventsKey) else { return }
        if let decoded = try? JSONDecoder().decode([Event].self, from: data) {
            events = decoded
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(events) else { return }
        defaults.set(data, forKey: Self.eventsKey)
    }

    /// 给 Widget 用的静态读取（不依赖 ObservableObject 实例）
    static func loadEvents() -> [Event] {
        let d = UserDefaults(suiteName: appGroupID) ?? .standard
        guard let data = d.data(forKey: eventsKey) else { return [] }
        return (try? JSONDecoder().decode([Event].self, from: data)) ?? []
    }

    // MARK: - 增删改查

    @discardableResult
    func add(_ event: Event) -> Event {
        var e = event
        e.id = UUID()
        events.append(e)
        sort()
        return e
    }

    func update(_ event: Event) {
        if let idx = events.firstIndex(where: { $0.id == event.id }) {
            events[idx] = event
            sort()
        }
    }

    func delete(_ event: Event) {
        events.removeAll { $0.id == event.id }
        NotificationManager.cancel(for: event.id)
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { events[$0].id }
        events.remove(atOffsets: offsets)
        ids.forEach { NotificationManager.cancel(for: $0) }
    }

    func event(withID id: UUID) -> Event? {
        events.first { $0.id == id }
    }

    // MARK: - 排序

    enum SortMode: String, CaseIterable, Identifiable {
        case date = "按日期"
        case days = "按剩余天数"
        case created = "按创建时间"
        var id: String { rawValue }
    }

    /// 排序：置顶优先，再按所选方式
    func sort(by mode: SortMode = .date) {
        events.sort { a, b in
            if a.isPinned != b.isPinned { return a.isPinned }
            switch mode {
            case .date:    return a.displayDate < b.displayDate
            case .days:    return a.dayDifference < b.dayDifference
            case .created: return a.createdAt < b.createdAt
            }
        }
    }

    // MARK: - 分组（用于列表分区）

    struct Section: Identifiable {
        let id: String
        let title: String
        let events: [Event]
    }

    var sections: [Section] {
        let pinned = events.filter { $0.isPinned }
        let rest = events.filter { !$0.isPinned }
        let today = rest.filter { $0.dayDifference == 0 }
        let upcoming = rest.filter { $0.dayDifference > 0 }
        let past = rest.filter { $0.dayDifference < 0 }

        var out: [Section] = []
        if !pinned.isEmpty { out.append(.init(id: "pinned", title: "置顶", events: pinned)) }
        if !today.isEmpty   { out.append(.init(id: "today", title: "今天", events: today)) }
        if !upcoming.isEmpty{ out.append(.init(id: "upcoming", title: "即将到来", events: upcoming)) }
        if !past.isEmpty    { out.append(.init(id: "past", title: "已经过去", events: past)) }
        return out
    }

    /// 最近一个值得展示的事件（首页概览卡 / Widget 用）
    var featuredEvent: Event? {
        events
            .filter { $0.dayDifference >= 0 }
            .sorted { $0.displayDate < $1.displayDate }
            .first
            ?? events.sorted { $0.displayDate > $1.displayDate }.first
    }

    // MARK: - 导出 / 导入

    func exportJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(events) else { return "[]" }
        return String(data: data, encoding: .utf8) ?? "[]"
    }

    @discardableResult
    func importJSON(_ text: String) -> Int {
        guard let data = text.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([Event].self, from: data) else {
            return -1
        }
        var count = 0
        for var e in decoded {
            e.id = UUID()
            if !events.contains(where: { $0.id == e.id }) {
                events.append(e)
                count += 1
            }
        }
        sort()
        return count
    }
}
