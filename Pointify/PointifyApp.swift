import SwiftUI

@main
struct PointifyApp: App {
    @StateObject private var store = PointStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
