import SwiftUI

// MARK: - List Response
struct PokemonListResponse: Codable {
    let count: Int
    let next: String?
    let results: [PokemonListItem]
}

struct PokemonListItem: Codable, Identifiable, Hashable {
    let name: String
    let url: String

    var id: Int {
        let parts = url.split(separator: "/")
        return Int(parts.last ?? "0") ?? 0
    }
}

// MARK: - Summary (enriched in background)
struct PokemonSummary: Identifiable {
    let id: Int
    let name: String
    var chineseName: String?
    var englishName: String?
    var japaneseName: String?
    var types: [String] = []
    var artworkURL: String?
    var spriteURL: String?
    var regionalNumber: Int?

    func displayName(for language: AppLanguage) -> String {
        switch language {
        case .chinese:  return chineseName  ?? name.capitalized
        case .english:  return englishName  ?? name.capitalized
        case .japanese: return japaneseName ?? name.capitalized
        }
    }

    // backward compat
    var displayName: String { chineseName ?? name.capitalized }
    var numberText: String { String(format: "#%04d", id) }

    var primaryType: PokemonTypeEnum? {
        guard let first = types.first else { return nil }
        return PokemonTypeEnum(rawValue: first)
    }

    var cardBackground: Color {
        primaryType?.color ?? Color(.systemGray5)
    }
}

// MARK: - Pokedex Response
struct PokedexResponse: Codable {
    let id: Int
    let name: String
    let pokemonEntries: [PokedexEntry]

    enum CodingKeys: String, CodingKey {
        case id, name
        case pokemonEntries = "pokemon_entries"
    }
}

struct PokedexEntry: Codable {
    let entryNumber: Int
    let pokemonSpecies: NamedAPIResource

    var speciesID: Int {
        let parts = pokemonSpecies.url.split(separator: "/")
        return Int(parts.last ?? "0") ?? 0
    }

    enum CodingKeys: String, CodingKey {
        case entryNumber = "entry_number"
        case pokemonSpecies = "pokemon_species"
    }
}

// MARK: - Region
enum PokedexRegion: String, CaseIterable, Identifiable {
    case national
    case kanto
    case johto    = "original-johto"
    case hoenn
    case sinnoh   = "original-sinnoh"
    case unova    = "original-unova"
    case kalos    = "kalos-central"
    case alola    = "original-alola"
    case galar
    case hisui
    case paldea

    var id: String { rawValue }

    var chineseName: String {
        switch self {
        case .national: return "全国"
        case .kanto:    return "关都"
        case .johto:    return "城都"
        case .hoenn:    return "丰缘"
        case .sinnoh:   return "神奥"
        case .unova:    return "合众"
        case .kalos:    return "卡洛斯"
        case .alola:    return "阿罗拉"
        case .galar:    return "伽勒尔"
        case .hisui:    return "洗翠"
        case .paldea:   return "帕底亚"
        }
    }

    var englishName: String {
        switch self {
        case .national: return "National"
        case .kanto:    return "Kanto"
        case .johto:    return "Johto"
        case .hoenn:    return "Hoenn"
        case .sinnoh:   return "Sinnoh"
        case .unova:    return "Unova"
        case .kalos:    return "Kalos"
        case .alola:    return "Alola"
        case .galar:    return "Galar"
        case .hisui:    return "Hisui"
        case .paldea:   return "Paldea"
        }
    }

    var japaneseName: String {
        switch self {
        case .national: return "全国"
        case .kanto:    return "カントー"
        case .johto:    return "ジョウト"
        case .hoenn:    return "ホウエン"
        case .sinnoh:   return "シンオウ"
        case .unova:    return "イッシュ"
        case .kalos:    return "カロス"
        case .alola:    return "アローラ"
        case .galar:    return "ガラル"
        case .hisui:    return "ヒスイ"
        case .paldea:   return "パルデア"
        }
    }

    func name(for language: AppLanguage) -> String {
        switch language {
        case .chinese:  return chineseName
        case .english:  return englishName
        case .japanese: return japaneseName
        }
    }

    var accentColor: Color {
        switch self {
        case .national: return Color(hex: "#3B82F6")
        case .kanto:    return Color(hex: "#CC0000")
        case .johto:    return Color(hex: "#C8A000")
        case .hoenn:    return Color(hex: "#005A8A")
        case .sinnoh:   return Color(hex: "#7B7B9B")
        case .unova:    return Color(hex: "#2A2A2A")
        case .kalos:    return Color(hex: "#2E6DB4")
        case .alola:    return Color(hex: "#E87820")
        case .galar:    return Color(hex: "#6B1E9A")
        case .hisui:    return Color(hex: "#4A6E28")
        case .paldea:   return Color(hex: "#BB1A34")
        }
    }
}

// MARK: - Detail
struct PokemonDetail: Codable, Identifiable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let baseExperience: Int?
    let sprites: PokemonSprites
    let types: [PokemonTypeSlot]
    let stats: [PokemonStatItem]
    let abilities: [PokemonAbilitySlot]
    let species: NamedAPIResource
    let moves: [PokemonMoveEntry]

    enum CodingKeys: String, CodingKey {
        case id, name, height, weight, sprites, types, stats, abilities, species, moves
        case baseExperience = "base_experience"
    }

    var artworkURL: String?      { sprites.artworkURL }
    var shinyArtworkURL: String? { sprites.shinyArtworkURL }
    var typeNames: [String]      { types.map(\.type.name) }
}

struct PokemonSprites: Codable {
    let frontDefault: String?
    let frontShiny: String?
    let other: OtherSprites?

    var artworkURL: String?      { other?.officialArtwork?.frontDefault }
    var shinyArtworkURL: String? { other?.officialArtwork?.frontShiny ?? frontShiny }
    var displayURL: String?      { artworkURL ?? frontDefault }

    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
        case frontShiny   = "front_shiny"
        case other
    }
}

struct OtherSprites: Codable {
    let officialArtwork: OfficialArtwork?

    enum CodingKeys: String, CodingKey {
        case officialArtwork = "official-artwork"
    }
}

struct OfficialArtwork: Codable {
    let frontDefault: String?
    let frontShiny: String?

    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
        case frontShiny   = "front_shiny"
    }
}

struct PokemonTypeSlot: Codable {
    let slot: Int
    let type: NamedAPIResource
}

struct PokemonStatItem: Codable {
    let baseStat: Int
    let effort: Int
    let stat: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case baseStat = "base_stat"
        case effort
        case stat
    }
}

struct PokemonAbilitySlot: Codable {
    let isHidden: Bool
    let ability: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case isHidden = "is_hidden"
        case ability
    }
}

// MARK: - Species
struct PokemonSpecies: Codable {
    let id: Int
    let name: String
    let names: [NameEntry]
    let flavorTextEntries: [FlavorTextEntry]
    let evolutionChain: URLResource
    let genera: [GenusEntry]
    let captureRate: Int
    let baseHappiness: Int?
    let hatchCounter: Int?
    let eggGroups: [NamedAPIResource]
    let genderRate: Int

    func name(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let n = names.first(where: { $0.language.name.lowercased() == code })?.name { return n }
        }
        return nil
    }

    func flavorText(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let entry = flavorTextEntries.last(where: { $0.language.name.lowercased() == code }) {
                return entry.flavorText
                    .replacingOccurrences(of: "\n", with: "")
                    .replacingOccurrences(of: "\u{000c}", with: "")
            }
        }
        return nil
    }

    func flavorText(for language: AppLanguage, generation: GameGeneration) -> String? {
        for versionName in generation.versions {
            for code in language.apiCodes {
                if let e = flavorTextEntries.last(where: { $0.language.name.lowercased() == code && $0.version.name == versionName }) {
                    return e.flavorText
                        .replacingOccurrences(of: "\n", with: "")
                        .replacingOccurrences(of: "\u{000c}", with: " ")
                }
            }
        }
        return flavorText(for: language)
    }

    func flavorText(for language: AppLanguage, versionGroup: String) -> String? {
        let versions = GameGeneration.versionsForGroup(versionGroup)
        for versionName in versions {
            for code in language.apiCodes {
                if let e = flavorTextEntries.last(where: { $0.language.name.lowercased() == code && $0.version.name == versionName }) {
                    return e.flavorText
                        .replacingOccurrences(of: "\n", with: "")
                        .replacingOccurrences(of: "\u{000c}", with: " ")
                }
            }
        }
        return nil
    }

    func genus(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let g = genera.first(where: { $0.language.name.lowercased() == code })?.genus { return g }
        }
        return nil
    }

    // backward compat
    var chineseName: String? { name(for: .chinese) }
    var chineseFlavorText: String? { flavorText(for: .chinese) }
    var chineseGenus: String? { genus(for: .chinese) }

    enum CodingKeys: String, CodingKey {
        case id, name, names, genera
        case flavorTextEntries = "flavor_text_entries"
        case evolutionChain = "evolution_chain"
        case captureRate = "capture_rate"
        case baseHappiness = "base_happiness"
        case hatchCounter = "hatch_counter"
        case eggGroups = "egg_groups"
        case genderRate = "gender_rate"
    }
}

struct NameEntry: Codable {
    let name: String
    let language: NamedAPIResource
}

struct FlavorTextEntry: Codable {
    let flavorText: String
    let language: NamedAPIResource
    let version: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case flavorText = "flavor_text"
        case language
        case version
    }
}

struct GenusEntry: Codable {
    let genus: String
    let language: NamedAPIResource
}

// MARK: - Ability
struct AbilityFlavorTextEntry: Codable {
    let flavorText: String
    let language: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case flavorText = "flavor_text"
        case language
    }
}

struct AbilityPokemonSlot: Codable {
    let isHidden: Bool
    let slot: Int
    let pokemon: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case isHidden = "is_hidden"
        case slot
        case pokemon
    }
}

struct AbilityDetail: Codable {
    let id: Int
    let name: String
    let names: [NameEntry]
    let flavorTextEntries: [AbilityFlavorTextEntry]
    let pokemon: [AbilityPokemonSlot]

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

    var chineseName: String? { localizedName(for: .chinese) }

    enum CodingKeys: String, CodingKey {
        case id, name, names, pokemon
        case flavorTextEntries = "flavor_text_entries"
    }
}

// MARK: - Evolution Chain
struct EvolutionChainResponse: Codable {
    let id: Int
    let chain: ChainLink
}

struct ChainLink: Codable {
    let species: NamedAPIResource
    let evolutionDetails: [EvolutionDetail]
    let evolvesTo: [ChainLink]

    var speciesID: Int {
        let parts = species.url.split(separator: "/")
        return Int(parts.last ?? "0") ?? 0
    }

    enum CodingKeys: String, CodingKey {
        case species
        case evolutionDetails = "evolution_details"
        case evolvesTo        = "evolves_to"
    }
}

// MARK: - Common
struct NamedAPIResource: Codable, Hashable {
    let name: String
    let url: String
}

struct URLResource: Codable {
    let url: String
}

// MARK: - Pokemon Type Enum
enum PokemonTypeEnum: String, CaseIterable {
    case normal, fire, water, electric, grass, ice
    case fighting, poison, ground, flying, psychic, bug
    case rock, ghost, dragon, dark, steel, fairy

    var chineseName: String {
        switch self {
        case .normal:   return "一般"
        case .fire:     return "火"
        case .water:    return "水"
        case .electric: return "电"
        case .grass:    return "草"
        case .ice:      return "冰"
        case .fighting: return "格斗"
        case .poison:   return "毒"
        case .ground:   return "地面"
        case .flying:   return "飞行"
        case .psychic:  return "超能力"
        case .bug:      return "虫"
        case .rock:     return "岩石"
        case .ghost:    return "幽灵"
        case .dragon:   return "龙"
        case .dark:     return "恶"
        case .steel:    return "钢"
        case .fairy:    return "妖精"
        }
    }

    var englishName: String {
        switch self {
        case .normal:   return "Normal"
        case .fire:     return "Fire"
        case .water:    return "Water"
        case .electric: return "Electric"
        case .grass:    return "Grass"
        case .ice:      return "Ice"
        case .fighting: return "Fighting"
        case .poison:   return "Poison"
        case .ground:   return "Ground"
        case .flying:   return "Flying"
        case .psychic:  return "Psychic"
        case .bug:      return "Bug"
        case .rock:     return "Rock"
        case .ghost:    return "Ghost"
        case .dragon:   return "Dragon"
        case .dark:     return "Dark"
        case .steel:    return "Steel"
        case .fairy:    return "Fairy"
        }
    }

    var japaneseName: String {
        switch self {
        case .normal:   return "ノーマル"
        case .fire:     return "ほのお"
        case .water:    return "みず"
        case .electric: return "でんき"
        case .grass:    return "くさ"
        case .ice:      return "こおり"
        case .fighting: return "かくとう"
        case .poison:   return "どく"
        case .ground:   return "じめん"
        case .flying:   return "ひこう"
        case .psychic:  return "エスパー"
        case .bug:      return "むし"
        case .rock:     return "いわ"
        case .ghost:    return "ゴースト"
        case .dragon:   return "ドラゴン"
        case .dark:     return "あく"
        case .steel:    return "はがね"
        case .fairy:    return "フェアリー"
        }
    }

    func name(for language: AppLanguage) -> String {
        switch language {
        case .chinese:  return chineseName
        case .english:  return englishName
        case .japanese: return japaneseName
        }
    }

    var color: Color {
        switch self {
        case .normal:   return Color(hex: "#A8A878")
        case .fire:     return Color(hex: "#F08030")
        case .water:    return Color(hex: "#6890F0")
        case .electric: return Color(hex: "#F8D030")
        case .grass:    return Color(hex: "#78C850")
        case .ice:      return Color(hex: "#98D8D8")
        case .fighting: return Color(hex: "#C03028")
        case .poison:   return Color(hex: "#A040A0")
        case .ground:   return Color(hex: "#E0C068")
        case .flying:   return Color(hex: "#A890F0")
        case .psychic:  return Color(hex: "#F85888")
        case .bug:      return Color(hex: "#A8B820")
        case .rock:     return Color(hex: "#B8A038")
        case .ghost:    return Color(hex: "#705898")
        case .dragon:   return Color(hex: "#7038F8")
        case .dark:     return Color(hex: "#705848")
        case .steel:    return Color(hex: "#B8B8D0")
        case .fairy:    return Color(hex: "#EE99AC")
        }
    }
}

// MARK: - Stat Enum
enum StatEnum: String {
    case hp
    case attack
    case defense
    case specialAttack  = "special-attack"
    case specialDefense = "special-defense"
    case speed

    var chineseName: String {
        switch self {
        case .hp:             return "HP"
        case .attack:         return "攻击"
        case .defense:        return "防御"
        case .specialAttack:  return "特攻"
        case .specialDefense: return "特防"
        case .speed:          return "速度"
        }
    }

    var englishName: String {
        switch self {
        case .hp:             return "HP"
        case .attack:         return "Attack"
        case .defense:        return "Defense"
        case .specialAttack:  return "Sp.Atk"
        case .specialDefense: return "Sp.Def"
        case .speed:          return "Speed"
        }
    }

    var japaneseName: String {
        switch self {
        case .hp:             return "HP"
        case .attack:         return "こうげき"
        case .defense:        return "ぼうぎょ"
        case .specialAttack:  return "とくこう"
        case .specialDefense: return "とくぼう"
        case .speed:          return "すばやさ"
        }
    }

    func name(for language: AppLanguage) -> String {
        switch language {
        case .chinese:  return chineseName
        case .english:  return englishName
        case .japanese: return japaneseName
        }
    }

    var color: Color {
        switch self {
        case .hp:             return Color(hex: "#FF5959")
        case .attack:         return Color(hex: "#F5AC78")
        case .defense:        return Color(hex: "#FAE078")
        case .specialAttack:  return Color(hex: "#9DB7F5")
        case .specialDefense: return Color(hex: "#A7DB8D")
        case .speed:          return Color(hex: "#FA92B2")
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 200, 200, 200)
        }
        self.init(.sRGB,
                  red:     Double(r) / 255,
                  green:   Double(g) / 255,
                  blue:    Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Game Generation
enum GameGeneration: Int, CaseIterable, Identifiable {
    case gen1 = 1, gen2, gen3, gen4, gen5, gen6, gen7, gen8, gen9

    var id: Int { rawValue }

    private static let romanNumerals = ["Ⅰ","Ⅱ","Ⅲ","Ⅳ","Ⅴ","Ⅵ","Ⅶ","Ⅷ","Ⅸ"]

    func shortName(for language: AppLanguage) -> String {
        switch language {
        case .chinese:
            switch self {
            case .gen1: return "关都"
            case .gen2: return "城都"
            case .gen3: return "丰缘"
            case .gen4: return "神奥"
            case .gen5: return "合众"
            case .gen6: return "卡洛斯"
            case .gen7: return "阿罗拉"
            case .gen8: return "伽勒尔"
            case .gen9: return "帕底亚"
            }
        case .english:
            switch self {
            case .gen1: return "Kanto"
            case .gen2: return "Johto"
            case .gen3: return "Hoenn"
            case .gen4: return "Sinnoh"
            case .gen5: return "Unova"
            case .gen6: return "Kalos"
            case .gen7: return "Alola"
            case .gen8: return "Galar"
            case .gen9: return "Paldea"
            }
        case .japanese:
            switch self {
            case .gen1: return "カントー"
            case .gen2: return "ジョウト"
            case .gen3: return "ホウエン"
            case .gen4: return "シンオウ"
            case .gen5: return "イッシュ"
            case .gen6: return "カロス"
            case .gen7: return "アローラ"
            case .gen8: return "ガラル"
            case .gen9: return "パルデア"
            }
        }
    }

    var versionGroups: [String] {
        switch self {
        case .gen1: return ["red-blue","yellow","red-green-japan","blue-japan"]
        case .gen2: return ["gold-silver","crystal"]
        case .gen3: return ["ruby-sapphire","emerald","firered-leafgreen","colosseum","xd"]
        case .gen4: return ["diamond-pearl","platinum","heartgold-soulsilver"]
        case .gen5: return ["black-white","black-2-white-2"]
        case .gen6: return ["x-y","omega-ruby-alpha-sapphire"]
        case .gen7: return ["sun-moon","ultra-sun-ultra-moon","lets-go-pikachu-lets-go-eevee"]
        case .gen8: return ["sword-shield","brilliant-diamond-shining-pearl","legends-arceus"]
        case .gen9: return ["scarlet-violet","champions","legends-za"]
        }
    }

    var versions: [String] {
        switch self {
        case .gen1: return ["red","blue","yellow","blue-japan","red-green"]
        case .gen2: return ["gold","silver","crystal"]
        case .gen3: return ["ruby","sapphire","emerald","firered","leafgreen"]
        case .gen4: return ["diamond","pearl","platinum","heartgold","soulsilver"]
        case .gen5: return ["black","white","black-2","white-2"]
        case .gen6: return ["x","y","omega-ruby","alpha-sapphire"]
        case .gen7: return ["sun","moon","ultra-sun","ultra-moon","lets-go-pikachu","lets-go-eevee"]
        case .gen8: return ["sword","shield","brilliant-diamond","shining-pearl","legends-arceus"]
        case .gen9: return ["scarlet","violet","legends-za","champions"]
        }
    }

    static func generation(forVersionGroup vg: String) -> GameGeneration? {
        allCases.first { $0.versionGroups.contains(vg) }
    }

    static func generation(forVersion v: String) -> GameGeneration? {
        allCases.first { $0.versions.contains(v) }
    }

    static let allVersionGroupsOrdered: [String] = [
        "red-blue", "yellow", "red-green-japan", "blue-japan",
        "gold-silver", "crystal",
        "ruby-sapphire", "emerald", "firered-leafgreen", "colosseum", "xd",
        "diamond-pearl", "platinum", "heartgold-soulsilver",
        "black-white", "black-2-white-2",
        "x-y", "omega-ruby-alpha-sapphire",
        "sun-moon", "ultra-sun-ultra-moon", "lets-go-pikachu-lets-go-eevee",
        "sword-shield", "brilliant-diamond-shining-pearl", "legends-arceus",
        "scarlet-violet", "champions", "legends-za"
    ]

    static func versionsForGroup(_ vg: String) -> [String] {
        switch vg {
        case "red-blue":                      return ["red", "blue"]
        case "yellow":                        return ["yellow"]
        case "red-green-japan":               return ["red-green"]
        case "blue-japan":                    return ["blue-japan"]
        case "gold-silver":                   return ["gold", "silver"]
        case "crystal":                       return ["crystal"]
        case "ruby-sapphire":                 return ["ruby", "sapphire"]
        case "emerald":                       return ["emerald"]
        case "firered-leafgreen":             return ["firered", "leafgreen"]
        case "colosseum":                     return ["colosseum"]
        case "xd":                            return ["xd"]
        case "diamond-pearl":                 return ["diamond", "pearl"]
        case "platinum":                      return ["platinum"]
        case "heartgold-soulsilver":          return ["heartgold", "soulsilver"]
        case "black-white":                   return ["black", "white"]
        case "black-2-white-2":               return ["black-2", "white-2"]
        case "x-y":                           return ["x", "y"]
        case "omega-ruby-alpha-sapphire":     return ["omega-ruby", "alpha-sapphire"]
        case "sun-moon":                      return ["sun", "moon"]
        case "ultra-sun-ultra-moon":          return ["ultra-sun", "ultra-moon"]
        case "lets-go-pikachu-lets-go-eevee": return ["lets-go-pikachu", "lets-go-eevee"]
        case "sword-shield":                  return ["sword", "shield"]
        case "brilliant-diamond-shining-pearl": return ["brilliant-diamond", "shining-pearl"]
        case "legends-arceus":                return ["legends-arceus"]
        case "scarlet-violet":                return ["scarlet", "violet"]
        case "champions":                     return ["champions"]
        case "legends-za":                    return ["legends-za"]
        default:                              return []
        }
    }

    static func versionGroupName(forVersion version: String) -> String? {
        allVersionGroupsOrdered.first { versionsForGroup($0).contains(version) }
    }

    static func versionGroupDisplayName(_ vg: String, language: AppLanguage) -> String {
        switch language {
        case .chinese:
            let map: [String: String] = [
                "red-blue": "红/蓝", "yellow": "黄",
                "red-green-japan": "赤/绿", "blue-japan": "蓝(日)",
                "gold-silver": "金/银", "crystal": "水晶",
                "ruby-sapphire": "红宝石/蓝宝石", "emerald": "绿宝石",
                "firered-leafgreen": "火红/叶绿",
                "colosseum": "战斗竞技场", "xd": "XD",
                "diamond-pearl": "钻石/珍珠", "platinum": "白金",
                "heartgold-soulsilver": "心金/魂银",
                "black-white": "黑/白", "black-2-white-2": "黑2/白2",
                "x-y": "X/Y", "omega-ruby-alpha-sapphire": "始祖红/蓝",
                "sun-moon": "太阳/月亮", "ultra-sun-ultra-moon": "究极日月",
                "lets-go-pikachu-lets-go-eevee": "皮卡丘/伊布",
                "sword-shield": "剑/盾",
                "brilliant-diamond-shining-pearl": "晶灿钻/明珍珠",
                "legends-arceus": "阿尔宙斯",
                "scarlet-violet": "朱/紫",
                "champions": "冠军旗帜", "legends-za": "传说ZA"
            ]
            return map[vg] ?? vg.replacingOccurrences(of: "-", with: "/")
        case .english:
            let map: [String: String] = [
                "red-blue": "Red/Blue", "yellow": "Yellow",
                "red-green-japan": "Red/Green", "blue-japan": "Blue(JP)",
                "gold-silver": "Gold/Silver", "crystal": "Crystal",
                "ruby-sapphire": "Ruby/Sapphire", "emerald": "Emerald",
                "firered-leafgreen": "FR/LG",
                "colosseum": "Colosseum", "xd": "XD",
                "diamond-pearl": "Diamond/Pearl", "platinum": "Platinum",
                "heartgold-soulsilver": "HG/SS",
                "black-white": "Black/White", "black-2-white-2": "B2/W2",
                "x-y": "X/Y", "omega-ruby-alpha-sapphire": "OR/AS",
                "sun-moon": "Sun/Moon", "ultra-sun-ultra-moon": "US/UM",
                "lets-go-pikachu-lets-go-eevee": "LGP/E",
                "sword-shield": "Sword/Shield",
                "brilliant-diamond-shining-pearl": "BD/SP",
                "legends-arceus": "Legends:Arceus",
                "scarlet-violet": "Scarlet/Violet",
                "champions": "Champions", "legends-za": "Legends:Z-A"
            ]
            return map[vg] ?? vg.replacingOccurrences(of: "-", with: " ").capitalized
        case .japanese:
            let map: [String: String] = [
                "red-blue": "赤/青", "yellow": "黄",
                "red-green-japan": "赤/緑", "blue-japan": "青(旧)",
                "gold-silver": "金/銀", "crystal": "クリスタル",
                "ruby-sapphire": "ルビー/サファイア", "emerald": "エメラルド",
                "firered-leafgreen": "FR/LG",
                "colosseum": "コロシアム", "xd": "XD",
                "diamond-pearl": "ダイヤ/パール", "platinum": "プラチナ",
                "heartgold-soulsilver": "HG/SS",
                "black-white": "ブラック/ホワイト", "black-2-white-2": "BW2",
                "x-y": "X/Y", "omega-ruby-alpha-sapphire": "OR/AS",
                "sun-moon": "サン/ムーン", "ultra-sun-ultra-moon": "US/UM",
                "lets-go-pikachu-lets-go-eevee": "LGP/E",
                "sword-shield": "ソード/シールド",
                "brilliant-diamond-shining-pearl": "BD/SP",
                "legends-arceus": "アルセウス",
                "scarlet-violet": "スカーレット/バイオレット",
                "champions": "Champions", "legends-za": "ZA"
            ]
            return map[vg] ?? vg.replacingOccurrences(of: "-", with: "/")
        }
    }

    static func versionGroupColor(_ vg: String) -> Color {
        switch vg {
        case "red-blue":                      return Color(hex: "#CC1111")
        case "yellow":                        return Color(hex: "#D4A900")
        case "red-green-japan":               return Color(hex: "#BB3300")
        case "blue-japan":                    return Color(hex: "#1144CC")
        case "gold-silver":                   return Color(hex: "#B8900C")
        case "crystal":                       return Color(hex: "#44AACC")
        case "ruby-sapphire":                 return Color(hex: "#AA0000")
        case "emerald":                       return Color(hex: "#007733")
        case "firered-leafgreen":             return Color(hex: "#DD4400")
        case "colosseum":                     return Color(hex: "#6633AA")
        case "xd":                            return Color(hex: "#334488")
        case "diamond-pearl":                 return Color(hex: "#5577CC")
        case "platinum":                      return Color(hex: "#8899BB")
        case "heartgold-soulsilver":          return Color(hex: "#BB8800")
        case "black-white":                   return Color(hex: "#111111")
        case "black-2-white-2":              return Color(hex: "#333333")
        case "x-y":                           return Color(hex: "#0044BB")
        case "omega-ruby-alpha-sapphire":     return Color(hex: "#BB1100")
        case "sun-moon":                      return Color(hex: "#FF8800")
        case "ultra-sun-ultra-moon":          return Color(hex: "#FF5500")
        case "lets-go-pikachu-lets-go-eevee": return Color(hex: "#FFAA00")
        case "sword-shield":                  return Color(hex: "#CC1133")
        case "brilliant-diamond-shining-pearl": return Color(hex: "#2255CC")
        case "legends-arceus":                return Color(hex: "#446688")
        case "scarlet-violet":                return Color(hex: "#882266")
        case "champions":                     return Color(hex: "#CC9900")
        case "legends-za":                    return Color(hex: "#1A6B1A")
        default:                              return Color(.systemGray)
        }
    }

    static func versionGroupRepresentativePokemonID(_ vg: String) -> Int? {
        switch vg {
        case "red-blue":                      return 150  // Mewtwo
        case "yellow":                        return 25   // Pikachu
        case "red-green-japan":               return 150  // Mewtwo
        case "blue-japan":                    return 150  // Mewtwo
        case "gold-silver":                   return 249  // Lugia
        case "crystal":                       return 245  // Suicune
        case "ruby-sapphire":                 return 383  // Groudon
        case "emerald":                       return 384  // Rayquaza
        case "firered-leafgreen":             return 6    // Charizard
        case "colosseum":                     return 244  // Entei
        case "xd":                            return 249  // Lugia
        case "diamond-pearl":                 return 483  // Dialga
        case "platinum":                      return 487  // Giratina
        case "heartgold-soulsilver":          return 250  // Ho-oh
        case "black-white":                   return 643  // Reshiram
        case "black-2-white-2":               return 646  // Kyurem
        case "x-y":                           return 716  // Xerneas
        case "omega-ruby-alpha-sapphire":     return 383  // Groudon
        case "sun-moon":                      return 791  // Solgaleo
        case "ultra-sun-ultra-moon":          return 800  // Necrozma
        case "lets-go-pikachu-lets-go-eevee": return 25   // Pikachu
        case "sword-shield":                  return 888  // Zacian
        case "brilliant-diamond-shining-pearl": return 483 // Dialga
        case "legends-arceus":                return 493  // Arceus
        case "scarlet-violet":                return 1007 // Koraidon
        case "champions":                     return 25   // Pikachu
        case "legends-za":                    return 718  // Zygarde
        default:                              return nil
        }
    }

    static func versionGroupPokemonSpriteURL(_ vg: String) -> URL? {
        guard let id = versionGroupRepresentativePokemonID(vg) else { return nil }
        return URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(id).png")
    }

    static func versionGroupAbbrev(_ vg: String) -> String {
        switch vg {
        case "red-blue":                      return "RB"
        case "yellow":                        return "Y"
        case "red-green-japan":               return "赤绿"
        case "blue-japan":                    return "蓝"
        case "gold-silver":                   return "GS"
        case "crystal":                       return "水晶"
        case "ruby-sapphire":                 return "RS"
        case "emerald":                       return "绿"
        case "firered-leafgreen":             return "FL"
        case "colosseum":                     return "Co"
        case "xd":                            return "XD"
        case "diamond-pearl":                 return "DP"
        case "platinum":                      return "Pt"
        case "heartgold-soulsilver":          return "HS"
        case "black-white":                   return "BW"
        case "black-2-white-2":              return "BW2"
        case "x-y":                           return "XY"
        case "omega-ruby-alpha-sapphire":     return "OR"
        case "sun-moon":                      return "SM"
        case "ultra-sun-ultra-moon":          return "US"
        case "lets-go-pikachu-lets-go-eevee": return "LG"
        case "sword-shield":                  return "SW"
        case "brilliant-diamond-shining-pearl": return "BD"
        case "legends-arceus":                return "LA"
        case "scarlet-violet":                return "SV"
        case "champions":                     return "C"
        case "legends-za":                    return "ZA"
        default:                              return "?"
        }
    }
}

// MARK: - Move Learn Method
enum MoveLearnMethod: String, CaseIterable, Hashable {
    case levelUp  = "level-up"
    case machine  = "machine"
    case egg      = "egg"
    case tutor    = "tutor"
    case reminder = "reminder"
    case train    = "train"

    static func from(_ s: String) -> MoveLearnMethod? { allCases.first { $0.rawValue == s } }

    func displayName(for language: AppLanguage) -> String {
        switch language {
        case .chinese:
            switch self {
            case .levelUp:   return "升级"
            case .machine:   return "招式学习器"
            case .egg:       return "蛋招式"
            case .tutor:     return "招式传授"
            case .reminder:  return "技能回忆"
            case .train:     return "训练"
            }
        case .english:
            switch self {
            case .levelUp:   return "Level Up"
            case .machine:   return "TM/HM"
            case .egg:       return "Egg"
            case .tutor:     return "Tutor"
            case .reminder:  return "Reminder"
            case .train:     return "Training"
            }
        case .japanese:
            switch self {
            case .levelUp:   return "レベルアップ"
            case .machine:   return "わざマシン"
            case .egg:       return "タマゴわざ"
            case .tutor:     return "おしえわざ"
            case .reminder:  return "おもいだす"
            case .train:     return "トレーニング"
            }
        }
    }
}

// MARK: - Pokemon Move Entry
struct PokemonMoveVersionDetail: Codable {
    let levelLearnedAt: Int
    let moveLearnMethod: NamedAPIResource
    let versionGroup: NamedAPIResource

    var learnMethod: MoveLearnMethod? { MoveLearnMethod.from(moveLearnMethod.name) }

    enum CodingKeys: String, CodingKey {
        case levelLearnedAt  = "level_learned_at"
        case moveLearnMethod = "move_learn_method"
        case versionGroup    = "version_group"
    }
}

struct PokemonMoveEntry: Codable {
    let move: NamedAPIResource
    let versionGroupDetails: [PokemonMoveVersionDetail]

    var moveId: Int? {
        let parts = move.url.split(separator: "/")
        return Int(parts.last ?? "")
    }

    enum CodingKeys: String, CodingKey {
        case move
        case versionGroupDetails = "version_group_details"
    }
}

// MARK: - Encounter
struct PokemonEncounterArea: Codable {
    let locationArea: NamedAPIResource
    let versionDetails: [EncounterVersionDetail]

    enum CodingKeys: String, CodingKey {
        case locationArea   = "location_area"
        case versionDetails = "version_details"
    }
}

struct EncounterVersionDetail: Codable {
    let maxChance: Int
    let version: NamedAPIResource
    let encounterDetails: [EncounterConditionDetail]

    enum CodingKeys: String, CodingKey {
        case maxChance        = "max_chance"
        case version
        case encounterDetails = "encounter_details"
    }
}

struct EncounterConditionDetail: Codable {
    let chance: Int
    let minLevel: Int
    let maxLevel: Int
    let method: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case chance
        case minLevel = "min_level"
        case maxLevel = "max_level"
        case method
    }
}

// MARK: - Evolution Detail
struct EvolutionDetail: Codable {
    let trigger: NamedAPIResource
    let minLevel: Int?
    let item: NamedAPIResource?
    let heldItem: NamedAPIResource?
    let minHappiness: Int?
    let minAffection: Int?
    let minBeauty: Int?
    let timeOfDay: String?
    let knownMove: NamedAPIResource?
    let knownMoveType: NamedAPIResource?
    let location: NamedAPIResource?
    let tradeSpecies: NamedAPIResource?
    let turnUpsideDown: Bool
    let needsOverworldRain: Bool
    let gender: Int?

    enum CodingKeys: String, CodingKey {
        case trigger
        case minLevel       = "min_level"
        case item
        case heldItem       = "held_item"
        case minHappiness   = "min_happiness"
        case minAffection   = "min_affection"
        case minBeauty      = "min_beauty"
        case timeOfDay      = "time_of_day"
        case knownMove      = "known_move"
        case knownMoveType  = "known_move_type"
        case location
        case tradeSpecies   = "trade_species"
        case turnUpsideDown = "turn_upside_down"
        case needsOverworldRain = "needs_overworld_rain"
        case gender
    }

    func conditionText(for language: AppLanguage) -> String {
        switch trigger.name {
        case "level-up":
            var parts: [String] = []
            if let level = minLevel, level > 0 {
                parts.append(language == .chinese ? "升至Lv.\(level)" :
                             language == .japanese ? "レベル\(level)" : "Lv.\(level)")
            }
            if let happiness = minHappiness, happiness > 0 {
                var h = language == .chinese ? "高友好度" :
                        language == .japanese ? "なかよし" : "Friendship"
                if let tod = timeOfDay, !tod.isEmpty {
                    h += "·" + timeOfDayStr(tod, language: language)
                }
                parts.append(h)
            }
            if let affection = minAffection, affection > 0 {
                parts.append(language == .chinese ? "高亲密度" :
                             language == .japanese ? "なかよし" : "Affection")
            }
            if let moveType = knownMoveType {
                let typeName = PokemonTypeEnum(rawValue: moveType.name)?.name(for: language) ?? moveType.name
                parts.append(language == .chinese ? "学会\(typeName)招式" :
                             language == .japanese ? "\(typeName)技習得" : "\(typeName) Move")
            }
            if let move = knownMove {
                parts.append(language == .chinese ? "学会\(move.name)" : "Know \(move.name)")
            }
            if let tod = timeOfDay, !tod.isEmpty, (minHappiness ?? 0) == 0, (minAffection ?? 0) == 0 {
                parts.append(timeOfDayStr(tod, language: language))
            }
            if needsOverworldRain {
                parts.append(language == .chinese ? "下雨" : language == .japanese ? "雨" : "Rain")
            }
            if turnUpsideDown {
                parts.append(language == .chinese ? "翻转" : "Upside Down")
            }
            if let g = gender {
                parts.append(g == 1 ? "♀" : "♂")
            }
            return parts.isEmpty ? (language == .chinese ? "升级" : language == .japanese ? "レベルアップ" : "Level Up") : parts.joined(separator: "\n")

        case "use-item":
            if let i = item { return localizedItemName(i.name, language: language) }
            return language == .chinese ? "使用道具" : "Use Item"

        case "trade":
            if let s = tradeSpecies {
                return language == .chinese ? "交换\n(\(s.name.capitalized))" : "Trade\n(\(s.name.capitalized))"
            }
            if let h = heldItem {
                let iname = localizedItemName(h.name, language: language)
                return language == .chinese ? "交换\n携带\(iname)" : "Trade\n+\(iname)"
            }
            return language == .chinese ? "交换" : language == .japanese ? "通信交換" : "Trade"

        case "shed":
            return language == .chinese ? "蜕变" : language == .japanese ? "脱皮" : "Shed"

        case "spin":
            return language == .chinese ? "旋转" : "Spin"

        case "three-critical-hits":
            return language == .chinese ? "三次要害" : "3 Crits"

        case "take-damage":
            return language == .chinese ? "受伤后" : "After Damage"

        case "tower-of-darkness":
            return language == .chinese ? "暗塔" : "Dark Tower"

        case "tower-of-waters":
            return language == .chinese ? "水塔" : "Water Tower"

        default:
            return trigger.name.replacingOccurrences(of: "-", with: " ").capitalized
        }
    }

    private func timeOfDayStr(_ tod: String, language: AppLanguage) -> String {
        switch tod {
        case "day":   return language == .chinese ? "白天" : language == .japanese ? "昼" : "Day"
        case "night": return language == .chinese ? "夜晚" : language == .japanese ? "夜" : "Night"
        case "dusk":  return language == .chinese ? "傍晚" : language == .japanese ? "夕方" : "Dusk"
        default:      return tod
        }
    }

    private func localizedItemName(_ name: String, language: AppLanguage) -> String {
        typealias T = (zh: String, en: String, ja: String)
        let m: [String: T] = [
            "fire-stone":       ("火焰之石","Fire Stone","ほのおのいし"),
            "water-stone":      ("水之石","Water Stone","みずのいし"),
            "thunder-stone":    ("雷之石","Thunder Stone","かみなりのいし"),
            "leaf-stone":       ("叶之石","Leaf Stone","リーフのいし"),
            "moon-stone":       ("月之石","Moon Stone","つきのいし"),
            "sun-stone":        ("太阳之石","Sun Stone","たいようのいし"),
            "shiny-stone":      ("光辉之石","Shiny Stone","ひかりのいし"),
            "dusk-stone":       ("暗夜之石","Dusk Stone","やみのいし"),
            "dawn-stone":       ("黎明之石","Dawn Stone","めざめのいし"),
            "ice-stone":        ("冰之石","Ice Stone","こおりのいし"),
            "kings-rock":       ("王者之证","King's Rock","おうじゃのしるし"),
            "dragon-scale":     ("龙鳞","Dragon Scale","りゅうのウロコ"),
            "metal-coat":       ("金属膜","Metal Coat","メタルコート"),
            "up-grade":         ("升级零件","Up-Grade","アップグレード"),
            "dubious-disc":     ("怪异碟片","Dubious Disc","あやしいパッチ"),
            "reaper-cloth":     ("死神斗篷","Reaper Cloth","れいかのぬの"),
            "electirizer":      ("电击驱动","Electirizer","エレキブースター"),
            "magmarizer":       ("岩浆驱动","Magmarizer","マグマブースター"),
            "protector":        ("保护盾","Protector","まもりのかいがら"),
            "oval-stone":       ("圆形石","Oval Stone","まんまるいし"),
            "razor-claw":       ("锋利之爪","Razor Claw","するどいツメ"),
            "razor-fang":       ("锋利之牙","Razor Fang","するどいキバ"),
            "prism-scale":      ("棱晶鳞片","Prism Scale","きれいなウロコ"),
            "sweet-apple":      ("甜苹果","Sweet Apple","あまいリンゴ"),
            "tart-apple":       ("酸苹果","Tart Apple","すっぱいリンゴ"),
            "cracked-pot":      ("裂纹茶壶","Cracked Pot","われたポット"),
            "black-augurite":   ("黑砾晶","Black Augurite","くろびかりのいし"),
            "peat-block":       ("泥炭块","Peat Block","でいたんのかたまり"),
            "linking-cord":     ("相连的绳子","Linking Cord","つながりのひも"),
            "auspicious-armor": ("吉兆之铠","Auspicious Armor","きっしょうのよろい"),
            "malicious-armor":  ("凶煞之铠","Malicious Armor","まがつのよろい"),
            "syrupy-apple":     ("糖浆苹果","Syrupy Apple","シロップのリンゴ"),
            "metal-alloy":      ("金属合金","Metal Alloy","メタルアロイ"),
        ]
        if let t = m[name] {
            switch language { case .chinese: return t.zh; case .english: return t.en; case .japanese: return t.ja }
        }
        return name.replacingOccurrences(of: "-", with: " ").capitalized
    }
}

// MARK: - Location Area
struct LocationAreaDetail: Codable {
    let names: [NameEntry]

    func localizedName(for language: AppLanguage) -> String? {
        for code in language.apiCodes {
            if let n = names.first(where: { $0.language.name.lowercased() == code })?.name { return n }
        }
        return names.first(where: { $0.language.name.lowercased() == "en" })?.name
    }
}
