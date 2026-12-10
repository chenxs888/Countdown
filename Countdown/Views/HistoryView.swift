import SwiftUI

/// 历史上的今天：查看任意日期发生的历史事件
struct HistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()

    private var events: [HistoryEvent] { HistoryData.events(for: date) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                }
                Section {
                    if events.isEmpty {
                        Text("这一天暂无收录的历史事件")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(events) { e in
                            HStack(alignment: .top, spacing: 10) {
                                Text(yearText(e.year))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.accentColor)
                                    .frame(width: 72, alignment: .leading)
                                Text(e.text)
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                } header: {
                    Text(dateTitle)
                }
            }
            .navigationTitle("历史上的今天")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } }
            }
        }
    }

    private var dateTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日"
        return "历史上的今天 · \(f.string(from: date))"
    }

    private func yearText(_ year: Int) -> String {
        year < 0 ? "前 \(abs(year)) 年" : "\(year) 年"
    }
}
