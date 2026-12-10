import Foundation
import LocalAuthentication

/// 隐私锁：Face ID / Touch ID / 设备密码
final class AuthManager: ObservableObject {
    static let shared = AuthManager()
    private let key = "privacy_lock_enabled"

    @Published var isLockEnabled: Bool {
        didSet { UserDefaults.standard.set(isLockEnabled, forKey: key) }
    }
    /// App 是否已解锁（锁关闭时恒为 true）
    @Published var isUnlocked: Bool = true

    private init() {
        isLockEnabled = UserDefaults.standard.bool(forKey: key)
    }

    /// 触发生物识别验证；设备不支持时直接放行
    func authenticate(completion: @escaping (Bool) -> Void) {
        guard isLockEnabled else {
            completion(true)
            return
        }
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            completion(true)
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "解锁「纪念日」") { success, _ in
            DispatchQueue.main.async {
                self.isUnlocked = success
                completion(success)
            }
        }
    }
}
