import Foundation

/// Saves a bounded, deduplicated list of searches in UserDefaults.
final class SearchHistoryStore {
    static let shared = SearchHistoryStore()
    private let key = "pokedex.recentSearches.v1"
    private(set) var queries: [String]
    private init() { queries = UserDefaults.standard.stringArray(forKey: key) ?? [] }

    func record(_ text: String) {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        queries.removeAll { $0.caseInsensitiveCompare(query) == .orderedSame }
        queries.insert(query, at: 0)
        queries = Array(queries.prefix(10))
        UserDefaults.standard.set(queries, forKey: key)
    }

    func clear() {
        queries.removeAll()
        UserDefaults.standard.removeObject(forKey: key)
    }
}
