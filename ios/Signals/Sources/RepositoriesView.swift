import SwiftUI

struct RepositoriesView: View {
    @EnvironmentObject private var store: SignalsStore
    @State private var query = ""

    private var repos: [Repository] {
        guard !query.isEmpty else { return store.recentRepos }
        return store.recentRepos.filter { repo in
            repo.name.localizedCaseInsensitiveContains(query) ||
            (repo.description?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            List(repos) { repo in
                Link(destination: repo.url) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(repo.name).font(.headline.monospaced()).foregroundStyle(.primary)
                            Spacer()
                            Label(starText(repo.stars), systemImage: "star.fill").font(.caption).foregroundStyle(.orange)
                        }
                        if let description = repo.description { Text(description).font(.subheadline).foregroundStyle(.secondary) }
                        if let language = repo.language { Text(language).font(.caption.weight(.medium)).foregroundStyle(.teal) }
                    }
                    .padding(.vertical, 4)
                }
            }
            .overlay {
                if !store.isLoading && repos.isEmpty {
                    ContentUnavailableView("No repositories", systemImage: "shippingbox")
                }
            }
            .navigationTitle("Repositories")
            .searchable(text: $query, prompt: "Search repositories")
            .refreshable { await store.refresh() }
        }
    }

    private func starText(_ count: Int) -> String {
        count >= 1_000 ? String(format: "%.1fk", Double(count) / 1_000) : String(count)
    }
}
