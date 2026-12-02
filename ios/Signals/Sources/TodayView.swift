import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: SignalsStore

    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.latestNews.isEmpty {
                    ProgressView("Loading Signals…")
                } else if store.latestNews.isEmpty {
                    ContentUnavailableView("No brief yet", systemImage: "newspaper", description: Text("The daily news brief will appear here after curation."))
                } else {
                    List(store.latestNews) { story in
                        Link(destination: story.url) {
                            VStack(alignment: .leading, spacing: 7) {
                                Text(story.title).font(.headline).foregroundStyle(.primary)
                                Text(story.why).font(.subheadline).foregroundStyle(.secondary)
                                HStack(spacing: 5) {
                                    Text(story.topic.uppercased())
                                    Text("·")
                                    Text(story.source)
                                }
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.teal)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .refreshable { await store.refresh() }
                }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { Task { await store.refresh() } } label: { Image(systemName: "arrow.clockwise") }
                        .accessibilityLabel("Refresh")
                }
            }
            .overlay(alignment: .bottom) {
                if let error = store.errorMessage {
                    Text(error).font(.footnote).padding(10).background(.thinMaterial, in: Capsule()).padding()
                }
            }
        }
    }
}
