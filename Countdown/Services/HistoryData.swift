import Foundation

/// 历史上的今天：内置历史事件（按公历月-日索引）
struct HistoryEvent: Identifiable {
    let month: Int
    let day: Int
    let year: Int
    let text: String
    var id: String { "\(month)-\(day)-\(year)-\(text)" }
}

enum HistoryData {
    static let events: [HistoryEvent] = [
        // 1 月
        HistoryEvent(month: 1, day: 1, year: 1912, text: "中华民国成立，孙中山就任临时大总统"),
        HistoryEvent(month: 1, day: 1, year: 2006, text: "中国全面取消农业税"),
        HistoryEvent(month: 1, day: 4, year: 1643, text: "物理学家牛顿诞生"),
        HistoryEvent(month: 1, day: 8, year: 1976, text: "周恩来总理逝世"),
        HistoryEvent(month: 1, day: 18, year: 1871, text: "德意志帝国成立"),
        HistoryEvent(month: 1, day: 27, year: 1756, text: "音乐家莫扎特诞生"),
        HistoryEvent(month: 1, day: 28, year: 1986, text: "挑战者号航天飞机失事"),
        // 2 月
        HistoryEvent(month: 2, day: 1, year: 2003, text: "哥伦比亚号航天飞机失事"),
        HistoryEvent(month: 2, day: 12, year: 1809, text: "达尔文诞生"),
        HistoryEvent(month: 2, day: 19, year: 1473, text: "天文学家哥白尼诞生"),
        HistoryEvent(month: 2, day: 19, year: 1997, text: "邓小平逝世"),
        // 3 月
        HistoryEvent(month: 3, day: 8, year: 1917, text: "俄国二月革命爆发"),
        HistoryEvent(month: 3, day: 12, year: 1925, text: "孙中山逝世"),
        HistoryEvent(month: 3, day: 14, year: 1879, text: "爱因斯坦诞生"),
        HistoryEvent(month: 3, day: 14, year: 2018, text: "物理学家霍金逝世"),
        HistoryEvent(month: 3, day: 22, year: 1832, text: "歌德逝世"),
        // 4 月
        HistoryEvent(month: 4, day: 1, year: 1976, text: "苹果公司成立"),
        HistoryEvent(month: 4, day: 15, year: 1912, text: "泰坦尼克号沉没"),
        HistoryEvent(month: 4, day: 22, year: 1970, text: "首个「世界地球日」"),
        HistoryEvent(month: 4, day: 23, year: 1564, text: "莎士比亚诞辰"),
        // 5 月
        HistoryEvent(month: 5, day: 1, year: 1889, text: "国际劳动节确立"),
        HistoryEvent(month: 5, day: 4, year: 1919, text: "五四运动爆发"),
        HistoryEvent(month: 5, day: 12, year: 2008, text: "汶川大地震"),
        HistoryEvent(month: 5, day: 29, year: 1953, text: "人类首次登顶珠穆朗玛峰"),
        // 6 月
        HistoryEvent(month: 6, day: 6, year: 1944, text: "诺曼底登陆"),
        HistoryEvent(month: 6, day: 13, year: 1831, text: "麦克斯韦诞生"),
        HistoryEvent(month: 6, day: 25, year: 1903, text: "乔治·奥威尔诞生"),
        // 7 月
        HistoryEvent(month: 7, day: 1, year: 1921, text: "中国共产党成立"),
        HistoryEvent(month: 7, day: 1, year: 1997, text: "香港回归"),
        HistoryEvent(month: 7, day: 4, year: 1776, text: "美国《独立宣言》发表"),
        HistoryEvent(month: 7, day: 20, year: 1969, text: "阿波罗 11 号首次载人登月"),
        // 8 月
        HistoryEvent(month: 8, day: 1, year: 1927, text: "南昌起义"),
        HistoryEvent(month: 8, day: 6, year: 1945, text: "广岛原子弹爆炸"),
        HistoryEvent(month: 8, day: 15, year: 1945, text: "日本宣布无条件投降"),
        HistoryEvent(month: 8, day: 24, year: 79, text: "维苏威火山喷发，庞贝被埋"),
        // 9 月
        HistoryEvent(month: 9, day: 9, year: 1976, text: "毛泽东逝世"),
        HistoryEvent(month: 9, day: 28, year: -551, text: "孔子诞辰"),
        HistoryEvent(month: 9, day: 30, year: 1949, text: "人民英雄纪念碑奠基"),
        // 10 月
        HistoryEvent(month: 10, day: 1, year: 1949, text: "中华人民共和国成立"),
        HistoryEvent(month: 10, day: 4, year: 1957, text: "人类首颗人造卫星发射"),
        HistoryEvent(month: 10, day: 16, year: 1964, text: "中国第一颗原子弹爆炸成功"),
        HistoryEvent(month: 10, day: 24, year: 1929, text: "华尔街股灾"),
        // 11 月
        HistoryEvent(month: 11, day: 11, year: 1918, text: "第一次世界大战结束"),
        HistoryEvent(month: 11, day: 24, year: 1859, text: "达尔文《物种起源》出版"),
        HistoryEvent(month: 11, day: 30, year: 1835, text: "马克·吐温诞生"),
        // 12 月
        HistoryEvent(month: 12, day: 10, year: 1901, text: "诺贝尔奖首次颁发"),
        HistoryEvent(month: 12, day: 17, year: 1903, text: "莱特兄弟首次动力飞行"),
        HistoryEvent(month: 12, day: 25, year: 1914, text: "一战西线「圣诞休战」"),
        HistoryEvent(month: 12, day: 26, year: 1893, text: "毛泽东诞辰"),
    ]

    /// 给定日期当天发生的历史事件
    static func events(for date: Date) -> [HistoryEvent] {
        let cal = Calendar.current
        let m = cal.component(.month, from: date)
        let d = cal.component(.day, from: date)
        return events.filter { $0.month == m && $0.day == d }
    }
}
