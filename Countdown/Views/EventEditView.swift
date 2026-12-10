import SwiftUI

struct EventEditView: View {
    @EnvironmentObject var store: EventStore
    @Environment(\.dismiss) private var dismiss

    let editingEvent: Event?

    @State private var title = ""
    @State private var date = Date()
    @State private var isLunar = false
    @State private var categoryID = Category.builtin[0].id
    @State private var isCountdown = true
    @State private var isPinned = false
    @State private var repeatYearly = false
    @State private var remindDaysBefore = -1
    @State private var remindHour = 9
    @State private var remindMinute = 0
    @State private var note = ""

    init(event: Event?) {
        self.editingEvent = event
    }

    private var isNew: Bool { editingEvent == nil }

    private var preview: Event {
        var e = Event(title: title, date: date, categoryID: categoryID, isCountdown: isCountdown)
        e.isLunar = isLunar
        e.repeatYearly = repeatYearly
        e.isPinned = isPinned
        return e
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("名称，例如「在一起的纪念日」", text: $title)
                    Picker("分类", selection: $categoryID) {
                        ForEach(CategoryStore.all) { c in
                            Label(c.name, systemImage: c.icon).tag(c.id)
                        }
                    }
                }

                Section {
                    Picker("类型", selection: $isCountdown) {
                        Text("倒数日").tag(true)
                        Text("纪念日（正数）").tag(false)
                    }
                    .pickerStyle(.segmented)
                }

                Section("日期") {
                    Toggle("农历日期", isOn: $isLunar)
                    LunarDatePicker(date: $date, isLunar: isLunar)
                        .frame(height: 160)
                    Toggle("每年重复", isOn: $repeatYearly)
                }

                Section("提醒") {
                    Picker("提醒时间", selection: $remindDaysBefore) {
                        Text("不提醒").tag(-1)
                        Text("当天提醒").tag(0)
                        Text("提前 1 天").tag(1)
                        Text("提前 3 天").tag(3)
                        Text("提前 7 天").tag(7)
                        Text("提前 30 天").tag(30)
                    }
                    if remindDaysBefore >= 0 {
                        DatePicker(
                            "提醒时刻",
                            selection: Binding(
                                get: {
                                    Calendar.current.date(bySettingHour: remindHour, minute: remindMinute, second: 0, of: Date()) ?? Date()
                                },
                                set: { new in
                                    let c = Calendar.current.dateComponents([.hour, .minute], from: new)
                                    remindHour = c.hour ?? 9
                                    remindMinute = c.minute ?? 0
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                    }
                }

                Section {
                    Toggle("置顶显示", isOn: $isPinned)
                    TextField("备注（可选）", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                }

                Section {
                    HStack {
                        Text("预览")
                        Spacer()
                        Text("还有 \(preview.displayCount) 天")
                            .fontWeight(.semibold)
                            .foregroundColor(preview.category.color)
                    }
                }

                Section {
                    Button {
                        save()
                    } label: {
                        Text(isNew ? "添加" : "保存")
                            .frame(maxWidth: .infinity)
                            .fontWeight(.semibold)
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle(isNew ? "添加纪念日" : "编辑纪念日")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard let e = editingEvent else { return }
        title = e.title
        date = e.date
        isLunar = e.isLunar
        categoryID = e.categoryID
        isCountdown = e.isCountdown
        isPinned = e.isPinned
        repeatYearly = e.repeatYearly
        remindDaysBefore = e.remindDaysBefore
        remindHour = e.remindHour
        remindMinute = e.remindMinute
        note = e.note
    }

    private func save() {
        var event = editingEvent ?? Event(title: "", date: date, categoryID: categoryID, isCountdown: isCountdown)
        event.title = title.trimmingCharacters(in: .whitespaces)
        event.date = date
        event.isLunar = isLunar
        event.categoryID = categoryID
        event.isCountdown = isCountdown
        event.isPinned = isPinned
        event.repeatYearly = repeatYearly
        event.remindDaysBefore = remindDaysBefore
        event.remindHour = remindHour
        event.remindMinute = remindMinute
        event.note = note

        if isNew {
            let added = store.add(event)
            NotificationManager.schedule(for: added)
        } else {
            store.update(event)
            NotificationManager.schedule(for: event)
        }
        dismiss()
    }
}
