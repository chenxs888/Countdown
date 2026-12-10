import Foundation
import SwiftUI

// MARK: - 分类（支持自定义）

struct Category: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var name: String
    var colorHex: String
    var icon: String

    var color: Color { Color(hex: colorHex) }

    /// 内置分类
    static let builtin: [Category] = [
        Category(id: "life",     name: "生活", colorHex: "4CD964", icon: "heart.fill"),
        Category(id: "love",     name: "恋爱", colorHex: "FF5C8A", icon: "heart.circle.fill"),
        Category(id: "work",     name: "工作", colorHex: "5AC8FA", icon: "briefcase.fill"),
        Category(id: "study",    name: "学习", colorHex: "A78BFA", icon: "book.fill"),
        Category(id: "birthday", name: "生日", colorHex: "FF9F0A", icon: "gift.fill"),
        Category(id: "festival", name: "节日", colorHex: "FF453A", icon: "star.fill"),
        Category(id: "trip",     name: "旅行", colorHex: "32ADE6", icon: "airplane"),
        Category(id: "other",    name: "其他", colorHex: "8E8E93", icon: "tag.fill"),
    ]

    /// 可选图标池（自定义分类时挑选）
    static let iconPool: [String] = [
        "heart.fill", "heart.circle.fill", "star.fill", "gift.fill", "birthday.cake.fill",
        "briefcase.fill", "book.fill", "graduationcap.fill", "airplane", "house.fill",
        "car.fill", "gamecontroller.fill", "pawprint.fill", "leaf.fill", "sun.max.fill",
        "moon.fill", "drop.fill", "flame.fill", "bolt.fill", "crown.fill",
        "flag.fill", "tag.fill", "clock.fill", "calendar", "bell.fill", "camera.fill",
        "music.note", "film.fill", "basketball.fill", "dumbbell.fill",
    ]

    var isBuiltin: Bool { Category.builtin.contains { $0.id == id } }
}

// MARK: - 分类存储（内置 + 自定义，App 与 Widget 共享）

enum CategoryStore {
    static let appGroupID = "group.com.dsh.countdown"
    static let customKey = "custom_categories_v1"

    static var all: [Category] { Category.builtin + custom }

    static var custom: [Category] {
        get {
            guard let data = UserDefaults(suiteName: appGroupID)?.data(forKey: customKey) else { return [] }
            return (try? JSONDecoder().decode([Category].self, from: data)) ?? []
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            UserDefaults(suiteName: appGroupID)?.set(data, forKey: customKey)
        }
    }

    static func category(withID id: String) -> Category {
        all.first { $0.id == id } ?? Category.builtin.last!
    }

    static func addCustom(name: String, colorHex: String, icon: String) -> Category {
        let cat = Category(id: UUID().uuidString, name: name, colorHex: colorHex, icon: icon)
        custom.append(cat)
        return cat
    }

    static func updateCustom(_ cat: Category) {
        if let idx = custom.firstIndex(where: { $0.id == cat.id }) {
            custom[idx] = cat
        }
    }

    static func deleteCustom(id: String) {
        custom.removeAll { $0.id == id }
    }
}

// MARK: - 十六进制颜色

extension Color {
    init(hex: String) {
        var value: UInt64 = 0
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        Scanner(string: s).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
