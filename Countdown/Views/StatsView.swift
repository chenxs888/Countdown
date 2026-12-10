import SwiftUI
import Charts

/// 数据统计：分类占比（环形图）+ 月度分布（柱状图）
struct StatsView: View {
    @EnvironmentObject var store: EventStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if store.events.isEmpty {
                    Text("暂无数据，先添加几个纪念日吧")
                        .foregroundStyle(.secondary)
                } else {
                    Section("分类占比") {
                        Chart {
                            ForEach(categoryStats) { item in
                                SectorMark(
                                    angle: .value("数量", item.count),
                                    innerRadius: .ratio(0.55),
                                    angularInset: 1.5
                                )
                                .foregroundStyle(item.color)
                                .cornerRadius(4)
                            }
                        }
                        .frame(height: 220)
                        .padding(.vertical, 4)

                        ForEach(categoryStats) { item in
                            HStack(spacing: 8) {
                                Circle().fill(item.color).frame(width: 10, height: 10)
                                Text(item.name)
                                Spacer()
                                Text("\(item.count) 个").foregroundStyle(.secondary)
                            }
                            .font(.subheadline)
                        }
                    }

                    Section("月度分布（近 12 个月）") {
                        Chart {
                            ForEach(monthStats) { item in
                                BarMark(
                                    x: .value("月份", item.month),
                                    y: .value("数量", item.count)
                                )
                                .foregroundStyle(Color.accentColor.gradient)
                                .cornerRadius(4)
                            }
                        }
                        .frame(height: 180)
                    }

                    Section {
                        HStack {
                            Text("总计")
                            Spacer()
                            Text("\(store.events.count) 个纪念日").foregroundStyle(.secondary)
                        }
                        HStack {
                            Text("置顶")
                            Spacer()
                            Text("\(store.events.filter(\.isPinned).count) 个").foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("统计")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } }
            }
        }
    }

    // MARK: 分类统计

    private struct CatStat: Identifiable {
        let id: String
        let name: String
        let count: Int
        let color: Color
    }

    private var categoryStats: [CatStat] {
        CategoryStore.all.compactMap { c in
            let count = store.events.filter { $0.categoryID == c.id }.count
            return count > 0 ? CatStat(id: c.id, name: c.name, count: count, color: c.color) : nil
        }
    }

    // MARK: 月度统计

    private struct MonthStat: Identifiable {
        let month: String
        let count: Int
        var id: String { month }
    }

    private var monthStats: [MonthStat] {
        let cal = Calendar.current
        let f = DateFormatter()
        f.dateFormat = "M月"
        var result: [MonthStat] = []
        for i in stride(from: 11, through: 0, by: -1) {
            guard let m = cal.date(byAdding: .month, value: -i, to: Date()) else { continue }
            let comps = cal.dateComponents([.year, .month], from: m)
            let count = store.events.filter { e in
                let ec = cal.dateComponents([.year, .month], from: e.date)
                return ec.year == comps.year && ec.month == comps.month
            }.count
            result.append(MonthStat(month: f.string(from: m), count: count))
        }
        return result
    }
}
