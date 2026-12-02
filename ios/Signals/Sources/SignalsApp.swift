import SwiftUI

@main
struct SignalsApp: App {
    @StateObject private var store = SignalsStore()

    var body: some Scene {
        WindowGroup {
            SignalsTabView()
                .environmentObject(store)
                .task { await store.loadIfNeeded() }
        }
    }
}
