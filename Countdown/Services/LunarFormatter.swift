import Foundation

/// 农历 / 日期格式化工具
enum LunarFormatter {
    private static let lunarCalendar = Calendar(identifier: .chinese)

    private static let monthNames = [
        "正月", "二月", "三月", "四月", "五月", "六月",
        "七月", "八月", "九月", "十月", "冬月", "腊月",
    ]
    private static let dayNames = [
        "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
        "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
        "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十",
    ]

    /// 农历字符串，如「腊月三十」「闰二月初五」
    static func lunarString(from date: Date) -> String {
        let comps = lunarCalendar.dateComponents([.month, .day, .isLeapMonth], from: date)
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        let isLeap = comps.isLeapMonth ?? false
        let monthName = (m >= 1 && m <= 12) ? monthNames[m - 1] : "\(m)月"
        let dayName = (d >= 1 && d <= 30) ? dayNames[d - 1] : "\(d)日"
        return (isLeap ? "闰" : "") + monthName + dayName
    }

    /// 公历字符串，如「2025年1月1日」
    static func solarString(from date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月d日"
        return f.string(from: date)
    }

    /// 简短公历，如「1月1日」
    static func shortSolarString(from date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日"
        return f.string(from: date)
    }

    /// 事件的完整日期文案：农历事件显示农历，否则显示公历
    static func eventDateString(_ event: Event) -> String {
        event.isLunar ? lunarString(from: event.displayDate) : solarString(from: event.displayDate)
    }
}
