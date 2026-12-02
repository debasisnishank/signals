import SwiftUI

struct IdeasView: View {
    @EnvironmentObject private var store: SignalsStore

    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.latestIdeas.isEmpty {
                    ProgressView("Loading ideas…")
                } else if store.latestIdeas.isEmpty {
                    ContentUnavailableView("No ideas yet", systemImage: "lightbulb", description: Text("The next daily curation will add source-linked app ideas."))
                } else {
                    List(store.latestIdeas) { idea in
                        VStack(alignment: .leading, spacing: 12) {
                            Text(idea.title).font(.title3.bold())
                            LabeledText(label: "Problem", value: idea.problem)
                            LabeledText(label: "First build", value: idea.firstBuild)
                            LabeledText(label: "Why mobile", value: idea.mobileFit)
                            LabeledText(label: "Validate", value: idea.validation)
                            if !idea.evidence.isEmpty {
                                Divider()
                                Text("Inspired by").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                ForEach(idea.evidence) { source in
                                    Link("\(source.title) · \(source.source) ↗", destination: source.url)
                                        .font(.footnote)
                                }
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .refreshable { await store.refresh() }
                }
            }
            .navigationTitle("Ideas")
        }
    }
}

private struct LabeledText: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased()).font(.caption.weight(.semibold)).foregroundStyle(.teal)
            Text(value).font(.subheadline).foregroundStyle(.secondary)
        }
    }
}
