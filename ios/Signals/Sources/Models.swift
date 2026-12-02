import Foundation

struct FeedCache: Decodable {
    let archive: Archive?
}

struct Archive: Decodable {
    let repos: [String: Repository]
    let posts: [String: LaunchPost]

    var reposList: [Repository] { Array(repos.values) }

    enum CodingKeys: String, CodingKey { case repos, posts, showhn }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        repos = try values.decodeIfPresent([String: Repository].self, forKey: .repos) ?? [:]
        posts = try values.decodeIfPresent([String: LaunchPost].self, forKey: .posts)
            ?? values.decodeIfPresent([String: LaunchPost].self, forKey: .showhn) ?? [:]
    }
}

struct Repository: Decodable, Identifiable {
    let name: String
    let description: String?
    let language: String?
    let stars: Int
    let url: URL
    let firstSeen: String

    var id: String { name }
}

struct LaunchPost: Decodable, Identifiable {
    let source: String
    let title: String
    let url: URL
    let points: Int
    let comments: Int
    let discussion: URL?
    let firstSeen: String

    var id: String { discussion?.absoluteString ?? url.absoluteString }
}

struct CuratedData: Decodable {
    let newsDays: [String: [NewsStory]]
    let ideaDays: [String: [AppIdea]]
    let picks: [String: Pick]

    enum CodingKeys: String, CodingKey {
        case newsDays, ideaDays, picks
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        newsDays = try values.decodeIfPresent([String: [NewsStory]].self, forKey: .newsDays) ?? [:]
        ideaDays = try values.decodeIfPresent([String: [AppIdea]].self, forKey: .ideaDays) ?? [:]
        picks = try values.decodeIfPresent([String: Pick].self, forKey: .picks) ?? [:]
    }
}

struct Pick: Decodable {
    let why: String
}

struct NewsStory: Decodable, Identifiable {
    let title: String
    let url: URL
    let source: String
    let topic: String
    let why: String

    var id: String { url.absoluteString }
}

struct AppIdea: Decodable, Identifiable {
    let title: String
    let problem: String
    let firstBuild: String
    let mobileFit: String
    let validation: String
    let evidence: [Evidence]

    var id: String { title }
}

struct Evidence: Decodable, Identifiable {
    let title: String
    let url: URL
    let source: String

    var id: String { url.absoluteString }
}

enum SignalCategory: String, CaseIterable, Identifiable {
    case all, picks, agents, ai, devtools, systems, apps, fun, other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: "All"
        case .picks: "Picks"
        case .agents: "Agents"
        case .ai: "AI & models"
        case .devtools: "Dev tools"
        case .systems: "Systems"
        case .apps: "Apps"
        case .fun: "Visual & fun"
        case .other: "Other"
        }
    }
}

struct ArchiveEntry: Identifiable {
    let id: String
    let date: String
    let title: String
    let detail: String?
    let url: URL
    let category: SignalCategory
    let metadata: String
    let pickWhy: String?
}

struct ArchiveDay: Identifiable {
    let date: String
    let entries: [ArchiveEntry]

    var id: String { date }
    var month: String { String(date.prefix(7)) }
}
