import Foundation

// MARK: - Generic List Response (move / item / ability)
struct ResourceListResponse: Codable {
    let count: Int
    let next: String?
    let results: [NamedAPIResource]
}

// MARK: - Move
struct MoveFlavorTextEntry: Codable {
    let flavorText: String
    let language: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case flavorText = "flavor_text"
        case language
    }
}

struct MoveDetail: Codable, Identifiable {
    let id: Int
    let name: String
    let accuracy: Int?
    let power: Int?
    let pp: Int?
    let priority: Int
    let damageClass: NamedAPIResource
    let type: NamedAPIResource
    let names: [NameEntry]
    let flavorTextEntries: [MoveFlavorTextEntry]
    let learnedByPokemon: [NamedAPIResource]

    func localizedName(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let n = names.first(where: { $0.language.name.lowercased() == code })?.name { return n }
        }
        return nil
    }

    func localizedDescription(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let entry = flavorTextEntries.last(where: { $0.language.name.lowercased() == code }) {
                return entry.flavorText
                    .replacingOccurrences(of: "\n", with: " ")
                    .replacingOccurrences(of: "\u{000c}", with: " ")
            }
        }
        return nil
    }

    var typeEnum: PokemonTypeEnum? { PokemonTypeEnum(rawValue: type.name) }

    enum CodingKeys: String, CodingKey {
        case id, name, accuracy, power, pp, priority, type, names
        case damageClass        = "damage_class"
        case flavorTextEntries  = "flavor_text_entries"
        case learnedByPokemon   = "learned_by_pokemon"
    }
}

// MARK: - Move Summary (for list display)
struct MoveSummary: Identifiable {
    let id: Int
    let name: String
    var localizedName: String?
    var typeName: String?
    var category: String?
    var power: Int?
    var accuracy: Int?
    var description: String?

    var displayName: String { localizedName ?? name.replacingOccurrences(of: "-", with: " ").capitalized }
    var typeEnum: PokemonTypeEnum? { typeName.flatMap { PokemonTypeEnum(rawValue: $0) } }
}

// MARK: - Item
struct ItemSprites: Codable {
    let defaultSprite: String?

    enum CodingKeys: String, CodingKey {
        case defaultSprite = "default"
    }
}

struct ItemFlavorTextEntry: Codable {
    let text: String
    let language: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case text
        case language
    }
}

struct ItemDetail: Codable, Identifiable {
    let id: Int
    let name: String
    let cost: Int?
    let sprites: ItemSprites?
    let names: [NameEntry]
    let flavorTextEntries: [ItemFlavorTextEntry]
    let category: NamedAPIResource

    func localizedName(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let n = names.first(where: { $0.language.name.lowercased() == code })?.name { return n }
        }
        return nil
    }

    func localizedDescription(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let entry = flavorTextEntries.last(where: { $0.language.name.lowercased() == code }) {
                return entry.text
                    .replacingOccurrences(of: "\n", with: " ")
                    .replacingOccurrences(of: "\u{000c}", with: " ")
            }
        }
        return nil
    }

    enum CodingKeys: String, CodingKey {
        case id, name, cost, sprites, names, category
        case flavorTextEntries = "flavor_text_entries"
    }
}

// MARK: - Item Summary (for list display)
struct ItemSummary: Identifiable {
    let id: Int
    let name: String
    var localizedName: String?
    var spriteURL: String?
    var description: String?
    var category: String?

    var displayName: String { localizedName ?? name.replacingOccurrences(of: "-", with: " ").capitalized }

    var pocket: String? {
        guard let category else { return nil }
        return ItemSummary.pocket(for: category)
    }

    static func pocket(for category: String) -> String {
        switch category {
        case "vitamins", "healing", "pp-recovery", "revival", "status-cures", "nature-mints":
            return "medicine"
        case "special-balls", "standard-balls", "apricorn-balls":
            return "pokeballs"
        case "all-machines":
            return "machines"
        case "effort-drop", "medicine", "other", "in-a-pinch", "picky-healing",
             "type-protection", "baking-only", "catching-bonus":
            return "berries"
        case "all-mail":
            return "mail"
        case "stat-boosts", "flutes", "miracle-shooter":
            return "battle"
        case "event-items", "gameplay", "plot-advancement", "unused",
             "apricorn-box", "data-cards", "z-crystals":
            return "key"
        default:
            return "misc"
        }
    }

    static func pocketDisplayName(_ pocket: String, language: AppLanguage) -> String {
        switch language {
        case .chinese:
            switch pocket {
            case "medicine":  return "药品"
            case "pokeballs": return "精灵球"
            case "machines":  return "技能机器"
            case "berries":   return "树果"
            case "mail":      return "信件"
            case "battle":    return "战斗道具"
            case "key":       return "重要道具"
            default:          return "杂物"
            }
        case .japanese:
            switch pocket {
            case "medicine":  return "くすり"
            case "pokeballs": return "ボール"
            case "machines":  return "わざマシン"
            case "berries":   return "きのみ"
            case "mail":      return "てがみ"
            case "battle":    return "バトル"
            case "key":       return "たいせつなもの"
            default:          return "どうぐ"
            }
        case .english:
            switch pocket {
            case "medicine":  return "Medicine"
            case "pokeballs": return "Poké Balls"
            case "machines":  return "TMs"
            case "berries":   return "Berries"
            case "mail":      return "Mail"
            case "battle":    return "Battle"
            case "key":       return "Key Items"
            default:          return "Items"
            }
        }
    }

    static let pocketOrder = ["medicine", "pokeballs", "machines", "berries", "battle", "key", "mail", "misc"]
}

// MARK: - Ability Summary (for list display)
struct AbilitySummary: Identifiable {
    let id: Int
    let name: String
    var localizedName: String?
    var description: String?

    var displayName: String { localizedName ?? name.replacingOccurrences(of: "-", with: " ").capitalized }
}
