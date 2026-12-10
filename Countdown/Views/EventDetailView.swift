import SwiftUI
import UIKit

struct EventDetailView: View {
    @EnvironmentObject var store: EventStore
    let event: Event

    @State private var shareImage: UIImage?
    @State private var showShare = false
    @State private var showEditor = false
    @State private var showDeleteConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 顶部大卡片
                VStack(spacing: 12) {
                    Label(event.title, systemImage: event.category.icon)
                        .font(.title2.bold())
                        .foregroundColor(event.category.color)
                        .padding(.top, 28)

                    Text("\(event.displayCount)")
                        .font(.system(size: 104, weight: .heavy, design: .rounded))
                        .foregroundColor(event.category.color)
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                        .padding(.horizontal)

                    Text(event.subtitle)
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    if event.isCountdown && event.dayDifference >= 0 {
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            Text(remainingText(at: context.date))
                                .font(.system(.subheadline, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(LunarFormatter.eventDateString(event))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if event.repeatYearly {
                        Text("每年重复")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(.tertiarySystemFill))
                            .cornerRadius(6)
                    }
                    Spacer().frame(height: 20)
                }
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [event.category.color.opacity(0.18), event.category.color.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                // 信息表
                VStack(spacing: 0) {
                    infoRow("类型", event.isCountdown ? "倒数日" : "纪念日")
                    Divider()
                    infoRow("分类", event.category.name)
                    Divider()
                    infoRow("日期", LunarFormatter.eventDateString(event))
                    Divider()
                    infoRow("重复", event.repeatYearly ? "每年重复" : "不重复")
                    Divider()
                    infoRow("提醒", remindText)
                    Divider()
                    infoRow("置顶", event.isPinned ? "是" : "否")
                    if !event.note.isEmpty {
                        Divider()
                        infoRow("备注", event.note)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.secondarySystemGroupedBackground))
                )

                // 操作按钮
                HStack(spacing: 12) {
                    Button {
                        shareImage = ShareCardRenderer.render(event: event)
                        showShare = true
                    } label: {
                        Label("分享卡片", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(event.category.color)

                    Button {
                        showEditor = true
                    } label: {
                        Label("编辑", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("删除这个纪念日", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding(.top, 4)
            }
            .padding()
        }
        .navigationTitle("详情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            if let img = shareImage {
                ShareSheet(items: [img])
            }
        }
        .sheet(isPresented: $showEditor) {
            EventEditView(event: event)
        }
        .confirmationDialog("确定删除这个纪念日？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                store.delete(event)
            }
        }
    }

    private func remainingText(at now: Date) -> String {
        let cal = Calendar.current
        let c = cal.dateComponents([.day, .hour, .minute, .second], from: now, to: event.displayDate)
        let d = max(0, c.day ?? 0)
        let h = max(0, c.hour ?? 0)
        let m = max(0, c.minute ?? 0)
        let s = max(0, c.second ?? 0)
        return d > 0 ? String(format: "%d天 %02d:%02d:%02d", d, h, m, s) : String(format: "%02d:%02d:%02d", h, m, s)
    }

    private var remindText: String {
        switch event.remindDaysBefore {
        case -1: return "不提醒"
        case 0:  return "当天 \(String(format: "%02d:%02d", event.remindHour, event.remindMinute))"
        default: return "提前 \(event.remindDaysBefore) 天 \(String(format: "%02d:%02d", event.remindHour, event.remindMinute))"
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

/// 系统分享面板封装
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
