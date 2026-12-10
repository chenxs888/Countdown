import SwiftUI
import UIKit

struct CategoryManagementView: View {
    @EnvironmentObject var store: EventStore
    @Environment(\.dismiss) private var dismiss
    @State private var editingCategory: Category?
    @State private var showAddSheet = false

    private var customCategories: [Category] { CategoryStore.custom }

    var body: some View {
        NavigationStack {
            List {
                Section("内置分类") {
                    ForEach(Category.builtin) { cat in
                        let count = store.events.filter { $0.categoryID == cat.id }.count
                        categoryRow(cat, count: count, editable: false)
                    }
                }

                Section("自定义分类") {
                    ForEach(customCategories) { cat in
                        let count = store.events.filter { $0.categoryID == cat.id }.count
                        categoryRow(cat, count: count, editable: true)
                    }
                    .onDelete(perform: deleteCustom)

                    Button {
                        editingCategory = nil
                        showAddSheet = true
                    } label: {
                        Label("新建自定义分类", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("分类")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                CategoryEditSheet(category: editingCategory)
            }
        }
    }

    private func categoryRow(_ cat: Category, count: Int, editable: Bool) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(cat.color.opacity(0.15))
                Image(systemName: cat.icon)
                    .foregroundColor(cat.color)
            }
            .frame(width: 32, height: 32)
            Text(cat.name)
            Spacer()
            Text("\(count)")
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if editable {
                editingCategory = cat
                showAddSheet = true
            }
        }
    }

    private func deleteCustom(at offsets: IndexSet) {
        let ids = offsets.map { customCategories[$0].id }
        for id in ids {
            // 事件回退到「其他」分类
            for event in store.events where event.categoryID == id {
                var e = event
                e.categoryID = "other"
                store.update(e)
            }
            CategoryStore.deleteCustom(id: id)
        }
    }
}

// MARK: - 分类编辑 / 新建

struct CategoryEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let category: Category?

    @State private var name = ""
    @State private var colorHex = "FF5C8A"
    @State private var icon = "heart.fill"

    private let palette: [String] = [
        "FF5C8A", "FF453A", "FF9F0A", "FFD60A", "4CD964",
        "32ADE6", "5AC8FA", "0A84FF", "A78BFA", "BF5AF2",
        "8E8E93", "6C6C70", "FF2D55", "30D158", "64D2FF",
    ]

    init(category: Category?) {
        self.category = category
    }

    private var isNew: Bool { category == nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("名称") {
                    TextField("分类名称", text: $name)
                }

                Section("颜色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                        ForEach(palette, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 38, height: 38)
                                .overlay(
                                    Circle().strokeBorder(
                                        hex == colorHex ? Color.primary : .clear,
                                        lineWidth: 2.5
                                    )
                                )
                                .onTapGesture { colorHex = hex }
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("图标") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
                        ForEach(Category.iconPool, id: \.self) { ic in
                            Image(systemName: ic)
                                .font(.system(size: 20))
                                .foregroundColor(icon == ic ? Color(hex: colorHex) : .primary)
                                .frame(width: 40, height: 40)
                                .background(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(icon == ic ? Color(hex: colorHex).opacity(0.15) : Color(.tertiarySystemFill))
                                )
                                .onTapGesture { icon = ic }
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(hex: colorHex).opacity(0.15))
                            Image(systemName: icon)
                                .foregroundColor(Color(hex: colorHex))
                        }
                        .frame(width: 44, height: 44)
                        Text(name.isEmpty ? "预览" : name)
                            .font(.headline)
                    }
                }

                Section {
                    Button {
                        save()
                    } label: {
                        Text(isNew ? "创建" : "保存")
                            .frame(maxWidth: .infinity)
                            .fontWeight(.semibold)
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle(isNew ? "新建分类" : "编辑分类")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear {
                if let c = category {
                    name = c.name
                    colorHex = c.colorHex
                    icon = c.icon
                }
            }
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if isNew {
            _ = CategoryStore.addCustom(name: trimmed, colorHex: colorHex, icon: icon)
        } else if var c = category {
            c.name = trimmed
            c.colorHex = colorHex
            c.icon = icon
            CategoryStore.updateCustom(c)
        }
        dismiss()
    }
}
