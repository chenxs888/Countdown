import SwiftUI

@main
struct CountdownApp: App {
    @StateObject private var store = EventStore()
    @ObservedObject private var auth = AuthManager.shared
    @Environment(\.scenePhase) private var scenePhase

    init() {
        NotificationManager.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(store)

                if auth.isLockEnabled && !auth.isUnlocked {
                    LockScreenView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .onChange(of: scenePhase) { newPhase in
                if newPhase == .active && auth.isLockEnabled {
                    auth.authenticate { _ in }
                }
            }
        }
    }
}

/// 隐私锁覆盖层：验证未通过时覆盖整个界面
struct LockScreenView: View {
    @ObservedObject private var auth = AuthManager.shared

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)
                Text("已锁定")
                    .font(.headline)
                Text("解锁后可查看你的纪念日")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("解锁") {
                    auth.authenticate { _ in }
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
            }
        }
    }
}
