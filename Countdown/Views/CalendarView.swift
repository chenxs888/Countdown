import SwiftUI

/// 月历视图：日历上标记纪念日，点击日期查看当天事件
struct CalendarView: View {
    @EnvironmentObject var store: EventStore
    @Environment(\.dismiss) private var dismiss

    @State private var currentMonth = Date()
    @State private var selectedDate = Date()

    private let calendar = Calendar.current
    private let weekdaySymbols = ["日", "一", "二", "三", "四", "五", "六"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthSwitcher
                weekdayHeader
                dayGrid
                Divider().padding(.vertical, 8)
                selectedDayEvents
            }
            .navigationTitle("日历")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } }
            }
        }
    }

    // MARK: 月份切换

    private var monthSwitcher: some View {
        HStack {
            Button { changeMonth(-1) } label: {
                Image(systemName: "chevron.left").padding(6)
            }
            Spacer()
            Text(monthTitle).font(.headline).frame(minWidth: 140)
            Spacer()
            Button { changeMonth(1) } label: {
                Image(systemName: "chevron.right").padding(6)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy年M月"
        return f.string(from: currentMonth)
    }

    private func changeMonth(_ delta: Int) {
        currentMonth = calendar.date(byAdding: .month, value: delta, to: currentMonth) ?? currentMonth
    }

    // MARK: 星期头

    private var weekdayHeader: some View {
        HStack {
            ForEach(weekdaySymbols, id: \.self) { d in
                Text(d)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }

    // MARK: 日期网格

    private var dayGrid: some View {
        let cells = daysInMonth
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    dayCell(date)
                } else {
                    Color.clear.frame(height: 42)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 6)
    }

    private func dayCell(_ date: Date) -> some View {
        let dayEvents = events(on: date)
        let isSel = calendar.isDate(date, inSameDayAs: selectedDate)
        let isTod = calendar.isDateInToday(date)

        return VStack(spacing: 4) {
            Text("\(calendar.component(.day, from: date))")
                .font(.callout)
                .frame(width: 28, height: 28)
                .background(isSel ? Color.accentColor : Color.clear)
                .foregroundColor(isSel ? .white : (isTod ? Color.accentColor : .primary))
                .clipShape(Circle())
                .overlay(
                    Circle().strokeBorder(isTod && !isSel ? Color.accentColor : .clear, lineWidth: 1)
                )
            HStack(spacing: 3) {
                ForEach(dayEvents.prefix(3)) { e in
                    Circle().fill(e.category.color).frame(width: 5, height: 5)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity, minHeight: 42)
        .contentShape(Rectangle())
        .onTapGesture { selectedDate = date }
    }

    private var daysInMonth: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: currentMonth),
              let days = calendar.range(of: .day, in: .month, for: currentMonth) else {
            return []
        }
        let firstWeekday = calendar.component(.weekday, from: interval.start) // 1=周日
        var cells: [Date?] = []
        for _ in 1..<firstWeekday { cells.append(nil) }
        for d in 0..<days.count {
            cells.append(calendar.date(byAdding: .day, value: d, to: interval.start))
        }
        while cells.count % 7 != 0 { cells.append(nil) }
        return cells
    }

    private func events(on date: Date) -> [Event] {
        store.events.filter { calendar.isDate($0.displayDate, inSameDayAs: date) }
    }

    // MARK: 当天事件

    private var selectedDayEvents: some View {
        let dayEvents = events(on: selectedDate)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(selectedDateString).font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(dayEvents.count) 个纪念日").font(.caption).foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            .padding(.bottom, 6)

            if dayEvents.isEmpty {
                Text("这一天没有纪念日").font(.footnote).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(dayEvents) { event in
                            EventRowView(event: event)
                                .padding(.horizontal)
                            if event.id != dayEvents.last?.id { Divider().padding(.leading, 74) }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var selectedDateString: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: selectedDate)
    }
}
