import Foundation
import SwiftUI

/// 数据备份 / 恢复
enum ExportService {
    /// 把导出的 JSON 写到临时文件，返回文件 URL
    static func temporaryFile(store: EventStore) -> URL? {
        let json = store.exportJSON()
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("纪念日备份-\(timestamp()).json")
        do {
            try json.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    private static func timestamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd-HHmmss"
        return f.string(from: Date())
    }
}
