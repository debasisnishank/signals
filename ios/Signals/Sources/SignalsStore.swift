import Foundation

@MainActor
final class SignalsStore: ObservableObject {
    @Published private(set) var feeds: FeedCache?
    @Published private(set) var curated: CuratedData?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let client = SignalsClient()
    private var hasLoaded = false

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await refresh()
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let feeds = client.fetch(FeedCache.self, from: .feeds)
            async let curated = client.fetch(CuratedData.self, from: .curated)
            self.feeds = try await feeds
            self.curated = try await curated
            hasLoaded = true
        } catch {
            errorMessage = "Couldn’t refresh Signals. Pull down to try again."
        }
    }

    var latestNews: [NewsStory] {
        guard let day = curated?.newsDays.keys.max() else { return [] }
        return curated?.newsDays[day] ?? []
    }

    var latestIdeas: [AppIdea] {
        guard let day = curated?.ideaDays.keys.max() else { return [] }
        return curated?.ideaDays[day] ?? []
    }

    var recentRepos: [Repository] {
        (feeds?.archive?.reposList ?? [])
            .sorted { lhs, rhs in
                if lhs.firstSeen != rhs.firstSeen { return lhs.firstSeen > rhs.firstSeen }
                return lhs.stars > rhs.stars
            }
    }

    var archiveDays: [ArchiveDay] {
        guard let archive = feeds?.archive else { return [] }
        var groups: [String: [ArchiveEntry]] = [:]
        let picks = curated?.picks ?? [:]

        for repository in archive.repos.values {
            let pick = picks[repository.name]?.why
            groups[repository.firstSeen, default: []].append(ArchiveEntry(
                id: repository.name,
                date: repository.firstSeen,
                title: repository.name,
                detail: repository.description,
                url: repository.url,
                category: categorize(repository.name, repository.description),
                metadata: "\(compactNumber(repository.stars)) ★\(repository.language.map { " · \($0)" } ?? "")",
                pickWhy: pick
            ))
        }

        for post in archive.posts.values {
            let key = post.discussion?.absoluteString ?? post.url.absoluteString
            let pick = picks[key]?.why
            groups[post.firstSeen, default: []].append(ArchiveEntry(
                id: key,
                date: post.firstSeen,
                title: post.title,
                detail: nil,
                url: post.url,
                category: categorize(post.title, nil),
                metadata: "\(sourceLabel(post.source)) · \(post.points) points · \(post.comments) comments",
                pickWhy: pick
            ))
        }

        return groups.map { date, entries in
            ArchiveDay(date: date, entries: entries.sorted { lhs, rhs in
                if lhs.pickWhy != nil && rhs.pickWhy == nil { return true }
                if lhs.pickWhy == nil && rhs.pickWhy != nil { return false }
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            })
        }.sorted { $0.date > $1.date }
    }

    private func compactNumber(_ number: Int) -> String {
        number >= 1_000 ? String(format: "%.1fk", Double(number) / 1_000) : String(number)
    }

    private func sourceLabel(_ source: String) -> String {
        switch source {
        case "showhn": "Show HN"
        case "launchhn": "Launch HN"
        case "lobsters": "Lobsters"
        default: "HN"
        }
    }

    private func categorize(_ title: String, _ description: String?) -> SignalCategory {
        let text = "\(title.replacingOccurrences(of: "-", with: " ")) \(description ?? "")".lowercased()
        if text.containsAny(["agent", "claude code", "codex", "coding harness", "computer use", " skill"]) { return .agents }
        if text.containsAny([" ai", "llm", "gpt", "claude", "model", "inference", "neural", " rag", "mlx", "qwen", "deepseek", "huggingface", "machine learning", "embedding"]) { return .ai }
        if text.containsAny(["ide", "debugger", " cli", " tui", " sdk", "compiler", "linter", " git", "editor", "terminal", "cron", "monitor", "diagram", " api", "framework", "testing", "profiler"]) { return .devtools }
        if text.containsAny(["linux", "kernel", "sandbox", "gpu", "npu", "wine", "virtual", "container", "docker", "kubernetes", "encryption", "security", "database", "filesystem", "rootless"]) { return .systems }
        if text.containsAny(["alternative", " mac", " ios", "android", "desktop", "budget", "photoshop"]) { return .apps }
        if text.containsAny(["game", "globe", "map", "atlas", "3d", "font", "chess", "pokemon", "camera", "art"]) { return .fun }
        return .other
    }
}

private extension String {
    func containsAny(_ values: [String]) -> Bool { values.contains { contains($0) } }
}

private enum DataEndpoint {
    case feeds
    case curated

    var url: URL {
        let path: String
        switch self {
        case .feeds: path = "feed-cache.json"
        case .curated: path = "curated.json"
        }
        return URL(string: "https://raw.githubusercontent.com/debasisnishank/signals/main/src/data/\(path)")!
    }
}

private struct SignalsClient {
    private let cache = URLCache(memoryCapacity: 2_000_000, diskCapacity: 10_000_000)

    func fetch<T: Decodable>(_ type: T.Type, from endpoint: DataEndpoint) async throws -> T {
        var request = URLRequest(url: endpoint.url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 20
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = cache
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        let (data, response) = try await URLSession(configuration: configuration).data(for: request)
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
