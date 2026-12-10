import SwiftUI

struct EventListView: View {
    @EnvironmentObject var store: EventStore
    @State private var showEditor = false
    @State private var editingEvent: Event?
    @State private var showCategories = false
    @State private var showSettings = false
    @State private var showCalendar = false
    @State private var showStats = false
    @State private var showHistory = false
    @State private var searchText = ""
    @State private var sortMode: EventStore.SortMode = .date

    private var filteredEvents: [Event] {
        let sorted = {
            var copy = store.events
            copy = copy.sorted { a, b in
                if a.isPinned != b.isPinned { return a.isPinned }
                switch sortMode {
                case .date:    return a.displayDate < b.displayDate
                case .days:    return a.dayDifference < b.dayDifference
                case .created: return a.createdAt < b.createdAt
                }
            }
            return copy
        }()
        guard !searchText.isEmpty else { return sorted }
        let q = searchText.trimmingCharacters(in: .whitespaces)
        return sorted.filter {
            $0.title.localizedCaseInsensitiveContains(q) ||
            $0.category.name.localizedCaseInsensitiveContains(q) ||
            $0.note.localizedCaseInsensitiveContains(q)
        }
    }

    private var filteredSections: [EventStore.Section] {
        let list = filteredEvents
        let pinned = list.filter { $0.isPinned }
        let rest = list.filter { !$0.isPinned }
        let today = rest.filter { $0.dayDifference == 0 }
        let upcoming = rest.filter { $0.dayDifference > 0 }
        let past = rest.filter { $0.dayDifference < 0 }

        var out: [EventStore.Section] = []
        if !pinned.isEmpty { out.append(.init(id: "pinned", title: "置顶", events: pinned)) }
        if !today.isEmpty   { out.append(.init(id: "today", title: "今天", events: today)) }
        if !upcoming.isEmpty{ out.append(.init(id: "upcoming", title: "即将到来", events: upcoming)) }
        if !past.isEmpty    { out.append(.init(id: "past", title: "已经过去", events: past)) }
        return out
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.events.isEmpty {
                    emptyView
                } else {
                    list
                }
            }
            .navigationTitle("纪念日")
            .searchable(text: $searchText, prompt: "搜索名称、分类或备注")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("排序", selection: $sortMode) {
                            ForEach(EventStore.SortMode.allCases) { m in
                                Text(m.rawValue).tag(m)
                            }
                        }
                        Divider()
                        Button { showCalendar = true } label: {
                            Label("日历", systemImage: "calendar")
                        }
                        Button { showStats = true } label: {
                            Label("统计", systemImage: "chart.pie")
                        }
                        Button { showHistory = true } label: {
                            Label("历史上的今天", systemImage: "clock.arrow.circlepath")
                        }
                        Divider()
                        Button { showCategories = true } label: {
                            Label("分类管理", systemImage: "square.grid.2x2")
                        }
                        Button { showSettings = true } label: {
                            Label("设置与备份", systemImage: "gearshape")
                        }
                    } label: {
                        Image(systemName: "square.grid.2x2")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingEvent = nil
                        showEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showEditor) {
                EventEditView(event: editingEvent)
            }
            .sheet(isPresented: $showCategories) {
                CategoryManagementView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showCalendar) {
                CalendarView()
            }
            .sheet(isPresented: $showStats) {
                StatsView()
            }
            .sheet(isPresented: $showHistory) {
                HistoryView()
            }
        }
    }

    private var list: some View {
        List {
            // 首页概览大卡片
            if searchText.isEmpty, let featured = store.featuredEvent {
                Section {
                    FeaturedCardView(event: featured)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }

            if !filteredSections.isEmpty {
                ForEach(filteredSections) { section in
                    Section {
                        ForEach(section.events) { event in
                            NavigationLink {
                                EventDetailView(event: event)
                            } label: {
                                EventRowView(event: event)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.delete(event)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                                Button {
                                    var e = event
                                    e.isPinned.toggle()
                                    store.update(e)
                                } label: {
                                    Label(event.isPinned ? "取消置顶" : "置顶", systemImage: "pin")
                                }
                                .tint(.orange)
                            }
                        }
                    } header: {
                        Text(section.title)
                    }
                }
            } else if !searchText.isEmpty {
                Text("没有匹配的结果")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.insetGrouped)
    }

    private var emptyView: some View {
        VStack(spacing: 14) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("还没有任何纪念日")
                .font(.headline)
            Text("点右上角 + 添加第一个\n记录值得纪念的日子")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 首页概览大卡片

struct FeaturedCardView: View {
    let event: Event

    var body: some View {
        VStack(spacing: 8) {
            Label(event.title, systemImage: event.category.icon)
                .font(.title3.bold())
                .foregroundColor(event.category.color)
                .lineLimit(1)

            Text("\(event.displayCount)")
                .font(.system(size: 76, weight: .heavy, design: .rounded))
                .foregroundColor(event.category.color)
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(event.dayDifference == 0
                 ? event.subtitle
                 : (event.isCountdown ? "还剩 \(event.displayCount) 天" : "已经 \(event.displayCount) 天"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(LunarFormatter.eventDateString(event))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(
            LinearGradient(
                colors: [event.category.color.opacity(0.18), event.category.color.opacity(0.04)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
