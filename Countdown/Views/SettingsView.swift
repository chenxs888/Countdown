import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: EventStore
    @Environment(\.dismiss) private var dismiss

    @State private var showShare = false
    @State private var shareItems: [Any] = []
    @State private var showImport = false
    @State private var importText = ""
    @State private var importResult = ""

    @ObservedObject private var auth = AuthManager.shared

    var body: some View {
        NavigationStack {
            Form {
                Section("隐私") {
                    Toggle("Face ID / 密码锁", isOn: $auth.isLockEnabled)
                    Text("开启后，每次进入 App 需通过 Face ID / Touch ID 或设备密码验证。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("数据备份") {
                    Button {
                        if let url = ExportService.temporaryFile(store: store) {
                            shareItems = [url]
                            showShare = true
                        }
                    } label: {
                        Label("导出全部数据（JSON 文件）", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        importText = store.exportJSON()
                        showImport = true
                    } label: {
                        Label("导入 / 恢复（粘贴 JSON）", systemImage: "square.and.arrow.down")
                    }
                }

                Section {
                    HStack {
                        Text("纪念日数量")
                        Spacer()
                        Text("\(store.events.count)")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("自定义分类")
                        Spacer()
                        Text("\(CategoryStore.custom.count)")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    Text("深色 / 浅色模式自动跟随系统设置。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(items: shareItems)
            }
            .sheet(isPresented: $showImport) {
                importView
            }
        }
    }

    private var importView: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TextEditor(text: $importText)
                    .font(.system(.caption, design: .monospaced))
                    .padding(8)
                if !importResult.isEmpty {
                    Text(importResult)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(8)
                }
            }
            .navigationTitle("导入 JSON")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { showImport = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("导入") {
                        let n = store.importJSON(importText)
                        importResult = n >= 0 ? "成功导入 \(n) 个纪念日" : "解析失败，请检查 JSON 格式"
                    }
                }
            }
        }
    }
}
