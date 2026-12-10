import SwiftUI
import UIKit

/// 农历日期选择器：切换公历/农历的 UIDatePicker 封装
struct LunarDatePicker: UIViewRepresentable {
    @Binding var date: Date
    var isLunar: Bool

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.maximumDate = Calendar.current.date(byAdding: .year, value: 100, to: Date())
        picker.minimumDate = Calendar.current.date(byAdding: .year, value: -100, to: Date())
        picker.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .valueChanged)
        return picker
    }

    func updateUIView(_ picker: UIDatePicker, context: Context) {
        picker.date = date
        picker.calendar = isLunar ? Calendar(identifier: .chinese) : .current
        picker.locale = Locale(identifier: "zh_CN")
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject {
        var parent: LunarDatePicker
        init(_ parent: LunarDatePicker) { self.parent = parent }

        @objc func changed(_ sender: UIDatePicker) {
            parent.date = sender.date
        }
    }
}
