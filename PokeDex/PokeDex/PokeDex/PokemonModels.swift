import Foundation

struct PokemonListResponse: Decodable {
    let count: Int
    let next: URL?
    let results: [PokemonSummary]
}

struct PokemonSummary: Decodable, Hashable {
    let name: String
    let url: URL
    var id: Int { Int(url.pathComponents.last(where: { !$0.isEmpty }) ?? "") ?? 0 }
    var title: String { name.replacingOccurrences(of: "-", with: " ").capitalized }
    init(name: String, url: URL) { self.name = name; self.url = url }
    init?(name: String, pokemonID: Int) {
        guard pokemonID > 0, let url = URL(string: "https://pokeapi.co/api/v2/pokemon/\(pokemonID)/") else { return nil }
        self.init(name: name, url: url)
    }
    var imageURL: URL? { URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png") }
}

struct PokemonDetail: Decodable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let baseExperience: Int?
    let abilities: [PokemonAbility]
    let types: [PokemonTypeSlot]
    let stats: [PokemonStat]
    let species: NamedResource?
    let sprites: PokemonSprites
    enum CodingKeys: String, CodingKey {
        case id, name, height, weight, abilities, types, stats, species, sprites
        case baseExperience = "base_experience"
    }
    var title: String { name.replacingOccurrences(of: "-", with: " ").capitalized }
    var artworkURL: URL? { sprites.other?.officialArtwork?.frontDefault ?? URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png") }
    var typeNames: String { types.map { $0.type.name.capitalized }.joined(separator: " • ") }
    var statText: [(String, Int)] { stats.map { ($0.stat.name.replacingOccurrences(of: "-", with: " ").capitalized, $0.baseStat) } }
}
struct PokemonAbility: Decodable { let ability: NamedResource; let isHidden: Bool; enum CodingKeys: String,CodingKey { case ability; case isHidden = "is_hidden" } }
struct PokemonTypeSlot: Decodable { let type: NamedResource }
struct PokemonStat: Decodable { let baseStat: Int; let stat: NamedResource; enum CodingKeys: String,CodingKey { case stat; case baseStat = "base_stat" } }
struct NamedResource: Decodable { let name: String; let url: URL? }
struct PokemonSprites: Decodable {
    let other: Other?
    struct Other: Decodable { let officialArtwork: Artwork?; enum CodingKeys:String,CodingKey { case officialArtwork = "official-artwork" } }
    struct Artwork: Decodable { let frontDefault: URL?; enum CodingKeys:String,CodingKey { case frontDefault = "front_default" } }
}
struct PokemonTypeResponse: Decodable { let pokemon: [Entry]; struct Entry: Decodable { let pokemon: PokemonSummary } }

enum SortOrder: Int, CaseIterable { case number, name
    var title: String { self == .number ? "Number" : "Name" }
}
struct PokemonFilter {
    var type: String = "all"
    var sort: SortOrder = .number
    var favoritesOnly = false
}

/// Search matching stays separate from view controllers and can be unit-tested.
enum PokemonSearch {
    static func apiLookupName(_ text: String) -> String {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            .trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        if let number = Int(cleaned), number > 0 { return String(number) }
        return cleaned.replacingOccurrences(of: " ", with: "-")
    }

    static func matches(_ pokemon: PokemonSummary, query: String) -> Bool {
        let cleaned = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if cleaned.isEmpty { return true }
        let withoutHash = cleaned.hasPrefix("#") ? String(cleaned.dropFirst()) : cleaned
        if let number = Int(withoutHash) { return pokemon.id == number }
        let normalized = withoutHash.replacingOccurrences(of: " ", with: "-")
        return pokemon.name.contains(normalized) || pokemon.title.lowercased().contains(withoutHash)
    }
}
