import Foundation

final class FavoritesStore {
    static let shared = FavoritesStore()
    static let didChange = Notification.Name("favoritesDidChange")
    private let key = "pokedex.saved.identifiers.v2"
    private(set) var ids: [String: Int]
    var names: Set<String> { Set(ids.keys) }
    private init() { ids = UserDefaults.standard.dictionary(forKey: key) as? [String: Int] ?? [:] }
    func contains(_ name: String) -> Bool { ids[name] != nil }

    func removeAll() {
        guard !ids.isEmpty else { return }
        ids.removeAll()
        UserDefaults.standard.set(ids, forKey: key)
        NotificationCenter.default.post(name: Self.didChange, object: nil)
    }
    @discardableResult func toggle(_ name: String, id: Int? = nil) -> Bool {
        let added: Bool
        if ids[name] != nil { ids.removeValue(forKey: name); added = false }
        else if let id, id > 0 { ids[name] = id; added = true }
        else { return false }
        UserDefaults.standard.set(ids, forKey: key)
        NotificationCenter.default.post(name: Self.didChange, object: nil)
        return added
    }
}
