import Foundation
import SwiftUI

// MARK: - 事件

struct Event: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var date: Date
    /// 是否为农历日期（date 存的是对应公历，显示时转农历）
    var isLunar: Bool = false
    /// 分类 ID（内置或自定义）
    var categoryID: String
    /// true = 倒数（还有 X 天）；false = 正数（已经 X 天，纪念日）
    var isCountdown: Bool
    var isPinned: Bool = false
    /// 每年重复（生日、纪念日、节日）
    var repeatYearly: Bool = false
    /// 提醒天数（-1 = 不提醒，0 = 当天，正数 = 提前 N 天）
    var remindDaysBefore: Int = -1
    /// 提醒时刻（小时 0-23）
    var remindHour: Int = 9
    /// 提醒时刻（分钟 0-59）
    var remindMinute: Int = 0
    var note: String = ""
    var createdAt: Date = Date()

    /// 分类（运行时解析，支持自定义）
    var category: Category { CategoryStore.category(withID: categoryID) }

    /// 展示用日期（重复事件自动换算到最近一次：今天或未来）
    var displayDate: Date {
        guard repeatYearly else { return date }
        let now = Date()

        if isLunar {
            // 农历每年重复：按农历年向前推进到最近一次（今天或未来）
            let lunar = Calendar(identifier: .chinese)
            let today = Calendar.current.startOfDay(for: now)
            var candidate = date
            var step = 0
            while lunar.startOfDay(for: candidate) < today && step < 400 {
                candidate = lunar.date(byAdding: .year, value: 1, to: candidate) ?? candidate
                step += 1
            }
            return candidate
        } else {
            // 公历每年重复：取今年同月同日，已过则推到明年
            let cal = Calendar.current
            var comps = cal.dateComponents([.year, .month, .day], from: date)
            let nowComps = cal.dateComponents([.year], from: now)
            comps.year = nowComps.year
            guard var candidate = cal.date(from: comps) else { return date }
            if candidate < cal.startOfDay(for: now) {
                candidate = cal.date(byAdding: .year, value: 1, to: candidate) ?? candidate
            }
            return candidate
        }
    }

    /// 天数差：正数 = 未来（倒数），负数 = 过去（正数纪念日）
    var dayDifference: Int {
        let cal = Calendar.current
        let target = cal.startOfDay(for: displayDate)
        let today = cal.startOfDay(for: Date())
        return cal.dateComponents([.day], from: today, to: target).day ?? 0
    }

    /// 主显示数字（恒为正）
    var displayCount: Int { abs(dayDifference) }

    /// 事件类型文案
    var typeLabel: String { isCountdown ? "倒数日" : "纪念日" }

    /// 副标题文案
    var subtitle: String {
        if dayDifference == 0 {
            return isCountdown ? "就是今天" : "就在今天"
        }
        if isCountdown {
            return dayDifference > 0 ? "距离目标还有" : "目标日已过"
        }
        return dayDifference < 0 ? "已经过去" : "还未到来"
    }
}
