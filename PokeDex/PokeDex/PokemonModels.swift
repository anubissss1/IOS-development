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
    let sprites: PokemonSprites
    enum CodingKeys: String, CodingKey {
        case id, name, height, weight, abilities, types, stats, sprites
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
struct PokemonFilter { var type: String = "all"; var sort: SortOrder = .number }
