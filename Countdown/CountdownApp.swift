import SwiftUI

@main
struct CountdownApp: App {
    @StateObject private var store = EventStore()

    init() {
        NotificationManager.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
