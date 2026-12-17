import Foundation

// MARK: - PokéAPI species and evolution response models

struct PokemonSpeciesInfo: Decodable {
    let evolutionChain: PokemonAPIResource?
    let flavorTextEntries: [PokemonFlavorEntry]

    enum CodingKeys: String, CodingKey {
        case evolutionChain = "evolution_chain"
        case flavorTextEntries = "flavor_text_entries"
    }

    var englishDescription: String? {
        guard let raw = flavorTextEntries.first(where: { $0.language.name == "en" })?.flavorText else {
            return nil
        }
        return raw.replacingOccurrences(of: "\u{000C}", with: " ")
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }
}

struct PokemonAPIResource: Decodable {
    let url: URL
}

struct PokemonFlavorEntry: Decodable {
    let flavorText: String
    let language: NamedResource

    enum CodingKeys: String, CodingKey {
        case flavorText = "flavor_text"
        case language
    }
}

struct PokemonEvolutionResponse: Decodable {
    let chain: PokemonEvolutionLink
}

/// A recursive tree. Some Pokémon (such as Eevee) have multiple branches.
struct PokemonEvolutionLink: Decodable {
    let species: NamedResource
    let evolutionDetails: [PokemonEvolutionRequirement]
    let evolvesTo: [PokemonEvolutionLink]

    enum CodingKeys: String, CodingKey {
        case species
        case evolutionDetails = "evolution_details"
        case evolvesTo = "evolves_to"
    }
}

struct PokemonEvolutionRequirement: Decodable {
    let trigger: NamedResource?
    let minLevel: Int?
    let item: NamedResource?
    let heldItem: NamedResource?
    let minHappiness: Int?
    let minAffection: Int?
    let timeOfDay: String?
    let knownMove: NamedResource?
    let knownMoveType: NamedResource?
    let location: NamedResource?
    let partyType: NamedResource?

    enum CodingKeys: String, CodingKey {
        case trigger, item, location
        case minLevel = "min_level"
        case heldItem = "held_item"
        case minHappiness = "min_happiness"
        case minAffection = "min_affection"
        case timeOfDay = "time_of_day"
        case knownMove = "known_move"
        case knownMoveType = "known_move_type"
        case partyType = "party_type"
    }

    var summary: String {
        var parts: [String] = []
        if let minLevel { parts.append("Level \(minLevel)") }
        if let item { parts.append("Use \(item.name.displayName)") }
        if let heldItem { parts.append("Hold \(heldItem.name.displayName)") }
        if let minHappiness { parts.append("Friendship \(minHappiness)+") }
        if let minAffection { parts.append("Affection \(minAffection)+") }
        if let knownMove { parts.append("Know \(knownMove.name.displayName)") }
        if let knownMoveType { parts.append("Know a \(knownMoveType.name.displayName) move") }
        if let partyType { parts.append("Party has a \(partyType.name.displayName) type") }
        if let location { parts.append("At \(location.name.displayName)") }
        if let timeOfDay, !timeOfDay.isEmpty { parts.append("At \(timeOfDay)") }
        if parts.isEmpty {
            switch trigger?.name {
            case "trade": parts.append("Trade")
            case "level-up": parts.append("Level up")
            case "use-item": parts.append("Evolution item")
            default: parts.append("Special evolution")
            }
        } else if trigger?.name == "trade" {
            parts.insert("Trade", at: 0)
        }
        return parts.joined(separator: " · ")
    }
}

struct PokemonEvolutionStage {
    let name: String
    let id: Int
    let depth: Int
    let requirement: String

    var title: String { name.displayName }
    var imageURL: URL? {
        guard id > 0 else { return nil }
        return URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png")
    }

    /// Preserves branching structure rather than assuming three linear stages.
    static func flatten(_ root: PokemonEvolutionLink) -> [PokemonEvolutionStage] {
        var stages: [PokemonEvolutionStage] = []
        func visit(_ node: PokemonEvolutionLink, depth: Int) {
            let lastPathComponent = node.species.url?.pathComponents.last(where: { !$0.isEmpty }) ?? ""
            let id = Int(lastPathComponent) ?? 0
            stages.append(PokemonEvolutionStage(
                name: node.species.name,
                id: id,
                depth: depth,
                requirement: depth == 0 ? "Base form" : (
                    node.evolutionDetails.isEmpty
                    ? "Special evolution"
                    : node.evolutionDetails.map(\.summary).joined(separator: " or "))
            ))
            for next in node.evolvesTo {
                visit(next, depth: depth + 1)
            }
        }
        visit(root, depth: 0)
        return stages
    }
}

private extension String {
    var displayName: String {
        replacingOccurrences(of: "-", with: " ").capitalized
    }
}
