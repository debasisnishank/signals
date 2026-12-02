import SwiftUI

struct SignalsTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sparkles") }
            DiscoveriesView()
                .tabItem { Label("Discoveries", systemImage: "calendar") }
            IdeasView()
                .tabItem { Label("Ideas", systemImage: "lightbulb") }
        }
        .tint(.teal)
    }
}
