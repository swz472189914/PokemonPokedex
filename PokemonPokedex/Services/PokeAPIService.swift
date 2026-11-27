import Foundation

actor PokeAPIService {
    static let shared = PokeAPIService()

    private let baseURL = "https://pokeapi.co/api/v2"
    private let session: URLSession
    private let urlCache: URLCache

    private var detailCache:       [Int: PokemonDetail]             = [:]
    private var speciesCache:      [Int: PokemonSpecies]            = [:]
    private var evolutionCache:    [String: EvolutionChainResponse] = [:]
    private var pokedexCache:      [String: PokedexResponse]        = [:]
    private var abilityCache:      [String: AbilityDetail]          = [:]
    private var moveCache:         [Int: MoveDetail]                = [:]
    private var moveCacheByName:   [String: MoveDetail]             = [:]
    private var itemCache:         [Int: ItemDetail]                = [:]
    private var encounterCache:    [Int: [PokemonEncounterArea]]    = [:]
    private var locationAreaCache: [String: LocationAreaDetail]     = [:]

    private init() {
        let cache = URLCache(memoryCapacity: 80 * 1024 * 1024,
                             diskCapacity: 500 * 1024 * 1024)
        let config = URLSessionConfiguration.default
        config.urlCache = cache
        config.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: config)
        urlCache = cache
    }

    func clearCache() {
        urlCache.removeAllCachedResponses()
    }

    func fetchPokemonList(limit: Int = 1025, offset: Int = 0) async throws -> PokemonListResponse {
        let key = "pokemon_list_\(limit)_\(offset)"
        if let local = LocalDataStore.shared.load(PokemonListResponse.self, key: key) { return local }
        let url = URL(string: "\(baseURL)/pokemon?limit=\(limit)&offset=\(offset)")!
        let result: PokemonListResponse = try await fetch(url: url)
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchPokedex(name: String) async throws -> PokedexResponse {
        if let cached = pokedexCache[name] { return cached }
        let key = "pokedex_\(name)"
        if let local = LocalDataStore.shared.load(PokedexResponse.self, key: key) {
            pokedexCache[name] = local; return local
        }
        let url = URL(string: "\(baseURL)/pokedex/\(name)")!
        let result: PokedexResponse = try await fetch(url: url)
        pokedexCache[name] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchPokemon(id: Int) async throws -> PokemonDetail {
        if let cached = detailCache[id] { return cached }
        let key = "pokemon_\(id)"
        if let local = LocalDataStore.shared.load(PokemonDetail.self, key: key) {
            detailCache[id] = local; return local
        }
        let url = URL(string: "\(baseURL)/pokemon/\(id)")!
        let result: PokemonDetail = try await fetch(url: url)
        detailCache[id] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchPokemonSpecies(id: Int) async throws -> PokemonSpecies {
        if let cached = speciesCache[id] { return cached }
        let key = "species_\(id)"
        if let local = LocalDataStore.shared.load(PokemonSpecies.self, key: key) {
            speciesCache[id] = local; return local
        }
        let url = URL(string: "\(baseURL)/pokemon-species/\(id)")!
        let result: PokemonSpecies = try await fetch(url: url)
        speciesCache[id] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchAbility(name: String) async throws -> AbilityDetail {
        if let cached = abilityCache[name] { return cached }
        let key = "ability_\(name)"
        if let local = LocalDataStore.shared.load(AbilityDetail.self, key: key) {
            abilityCache[name] = local; return local
        }
        let url = URL(string: "\(baseURL)/ability/\(name)")!
        let result: AbilityDetail = try await fetch(url: url)
        abilityCache[name] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchAbilityList(limit: Int = 400, offset: Int = 0) async throws -> ResourceListResponse {
        let key = "ability_list_\(limit)_\(offset)"
        if let local = LocalDataStore.shared.load(ResourceListResponse.self, key: key) { return local }
        let url = URL(string: "\(baseURL)/ability?limit=\(limit)&offset=\(offset)")!
        let result: ResourceListResponse = try await fetch(url: url)
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchMove(id: Int) async throws -> MoveDetail {
        if let cached = moveCache[id] { return cached }
        let key = "move_\(id)"
        if let local = LocalDataStore.shared.load(MoveDetail.self, key: key) {
            moveCache[id] = local; moveCacheByName[local.name] = local; return local
        }
        let url = URL(string: "\(baseURL)/move/\(id)")!
        let result: MoveDetail = try await fetch(url: url)
        moveCache[id] = result; moveCacheByName[result.name] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchMoveByName(_ name: String) async throws -> MoveDetail {
        if let cached = moveCacheByName[name] { return cached }
        let key = "move_name_\(name)"
        if let local = LocalDataStore.shared.load(MoveDetail.self, key: key) {
            moveCacheByName[name] = local; moveCache[local.id] = local; return local
        }
        let url = URL(string: "\(baseURL)/move/\(name)")!
        let result: MoveDetail = try await fetch(url: url)
        moveCacheByName[name] = result; moveCache[result.id] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchMoveList(limit: Int = 1000, offset: Int = 0) async throws -> ResourceListResponse {
        let key = "move_list_\(limit)_\(offset)"
        if let local = LocalDataStore.shared.load(ResourceListResponse.self, key: key) { return local }
        let url = URL(string: "\(baseURL)/move?limit=\(limit)&offset=\(offset)")!
        let result: ResourceListResponse = try await fetch(url: url)
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchItem(id: Int) async throws -> ItemDetail {
        if let cached = itemCache[id] { return cached }
        let key = "item_\(id)"
        if let local = LocalDataStore.shared.load(ItemDetail.self, key: key) {
            itemCache[id] = local; return local
        }
        let url = URL(string: "\(baseURL)/item/\(id)")!
        let result: ItemDetail = try await fetch(url: url)
        itemCache[id] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchItemList(limit: Int = 100, offset: Int = 0) async throws -> ResourceListResponse {
        let key = "item_list_\(limit)_\(offset)"
        if let local = LocalDataStore.shared.load(ResourceListResponse.self, key: key) { return local }
        let url = URL(string: "\(baseURL)/item?limit=\(limit)&offset=\(offset)")!
        let result: ResourceListResponse = try await fetch(url: url)
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchEncounters(pokemonId: Int) async throws -> [PokemonEncounterArea] {
        if let cached = encounterCache[pokemonId] { return cached }
        let key = "encounters_\(pokemonId)"
        if let local = LocalDataStore.shared.load([PokemonEncounterArea].self, key: key) {
            encounterCache[pokemonId] = local; return local
        }
        let url = URL(string: "\(baseURL)/pokemon/\(pokemonId)/encounters")!
        let result: [PokemonEncounterArea] = try await fetch(url: url)
        encounterCache[pokemonId] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchLocationArea(name: String) async throws -> LocationAreaDetail {
        if let cached = locationAreaCache[name] { return cached }
        let key = "location_area_\(name)"
        if let local = LocalDataStore.shared.load(LocationAreaDetail.self, key: key) {
            locationAreaCache[name] = local; return local
        }
        let url = URL(string: "\(baseURL)/location-area/\(name)")!
        let result: LocationAreaDetail = try await fetch(url: url)
        locationAreaCache[name] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    func fetchEvolutionChain(url urlString: String) async throws -> EvolutionChainResponse {
        if let cached = evolutionCache[urlString] { return cached }
        let key = "evolution_\(abs(urlString.hashValue))"
        if let local = LocalDataStore.shared.load(EvolutionChainResponse.self, key: key) {
            evolutionCache[urlString] = local; return local
        }
        let result: EvolutionChainResponse = try await fetch(url: URL(string: urlString)!)
        evolutionCache[urlString] = result
        LocalDataStore.shared.save(result, key: key)
        return result
    }

    private func fetch<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    enum APIError: LocalizedError {
        case invalidResponse
        var errorDescription: String? { "网络请求失败，请检查网络连接" }
    }
}
