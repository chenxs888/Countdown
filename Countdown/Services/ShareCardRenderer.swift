import Foundation
import SwiftUI
import UIKit

/// 分享卡片视图：多种样式渲染生成分享图片。
struct ShareCardView: View {
    let event: Event
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            event.category.color
                .frame(height: 10)

            VStack(spacing: 14) {
                Label(event.title, systemImage: event.category.icon)
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)

                Text("\(event.displayCount)")
                    .font(.system(size: 92, weight: .heavy, design: .rounded))
                    .foregroundColor(event.category.color)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Text(event.dayDifference == 0 ? "今天" : "天")
                    .font(.headline)
                    .foregroundColor(.secondary)

                VStack(spacing: 4) {
                    Text(LunarFormatter.eventDateString(event))
                    Text(event.subtitle)
                        .font(.footnote)
                }
                .font(.subheadline)
                .foregroundColor(.secondary)

                if !event.note.isEmpty {
                    Text(event.note)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            .padding(24)

            HStack {
                Image(systemName: "heart.fill")
                    .font(.caption2)
                    .foregroundColor(event.category.color)
                Text("纪念日 · Countdown")
                    .font(.caption2)
                    .foregroundColor(.tertiary)
            }
            .padding(.bottom, 14)
        }
        .frame(width: 360, height: 460)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color(.separator), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 18, y: 8)
    }
}

enum ShareCardRenderer {
    /// 生成 UIImage；失败返回 nil
    @MainActor
    static func render(event: Event) -> UIImage? {
        let view = ShareCardView(event: event)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        return renderer.uiImage
    }
}
