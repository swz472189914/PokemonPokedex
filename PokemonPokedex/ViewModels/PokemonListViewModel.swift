import SwiftUI

@MainActor
class PokemonListViewModel: ObservableObject {
    @Published var allPokemon:     [PokemonSummary] = []
    @Published var isLoading       = true
    @Published var errorMessage:   String?
    @Published var searchText      = ""
    @Published var selectedType:   String? = nil
    @Published var selectedRegion: PokedexRegion = .national
    @Published var enrichedCount   = 0

    private var regionCache:   [PokedexRegion: [PokemonSummary]] = [:]
    private var loadGeneration = 0

    // MARK: - Filtered list
    func filteredPokemon(language: AppLanguage = .chinese) -> [PokemonSummary] {
        var result = allPokemon
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(q)
                    || ($0.chineseName?.contains(searchText) ?? false)
                    || ($0.englishName?.lowercased().contains(q) ?? false)
                    || ($0.japaneseName?.contains(searchText) ?? false)
                    || $0.numberText.contains(q)
            }
        }
        if let type = selectedType {
            result = result.filter { $0.types.contains(type) }
        }
        return result
    }

    var filteredPokemon: [PokemonSummary] { filteredPokemon() }

    var totalCount:   Int  { allPokemon.count }
    var isEnriching:  Bool { enrichedCount < totalCount && !isLoading }

    // MARK: - Initial load
    func loadAll() async {
        await loadRegion(.national)
    }

    // MARK: - Region switch
    func switchRegion(_ region: PokedexRegion) async {
        guard region != selectedRegion else { return }

        selectedRegion = region
        searchText     = ""
        selectedType   = nil
        loadGeneration += 1
        let gen = loadGeneration

        if let cached = regionCache[region], !cached.isEmpty {
            allPokemon    = cached
            enrichedCount = cached.filter { !$0.types.isEmpty }.count
            return
        }

        await loadRegion(region, generation: gen)
    }

    // MARK: - Load region data
    private func loadRegion(_ region: PokedexRegion, generation: Int? = nil) async {
        let gen = generation ?? loadGeneration
        isLoading     = true
        errorMessage  = nil
        enrichedCount = 0

        do {
            let summaries = try await fetchSummaries(for: region)
            guard gen == loadGeneration else { return }

            allPokemon = summaries
            isLoading  = false

            await enrichInBackground(summaries: summaries, region: region, generation: gen)
        } catch {
            guard gen == loadGeneration else { return }
            isLoading    = false
            errorMessage = error.localizedDescription
        }
    }

    private func fetchSummaries(for region: PokedexRegion) async throws -> [PokemonSummary] {
        if region == .national {
            let list = try await PokeAPIService.shared.fetchPokemonList(limit: 1025)
            return list.results.map { PokemonSummary(id: $0.id, name: $0.name) }
        } else {
            let dex = try await PokeAPIService.shared.fetchPokedex(name: region.rawValue)
            return dex.pokemonEntries.map { entry in
                PokemonSummary(id: entry.speciesID,
                               name: entry.pokemonSpecies.name,
                               regionalNumber: entry.entryNumber)
            }
        }
    }

    // MARK: - Background enrichment
    private func enrichInBackground(summaries: [PokemonSummary],
                                    region: PokedexRegion,
                                    generation: Int) async {
        var local    = summaries
        let indexMap = Dictionary(uniqueKeysWithValues:
            local.enumerated().map { ($1.id, $0) })

        await withTaskGroup(of: (Int, PokemonDetail?, PokemonSpecies?).self) { group in
            for summary in local {
                group.addTask {
                    async let detail  = try? PokeAPIService.shared.fetchPokemon(id: summary.id)
                    async let species = try? PokeAPIService.shared.fetchPokemonSpecies(id: summary.id)
                    return await (summary.id, detail, species)
                }
            }

            for await (id, detail, species) in group {
                guard let idx = indexMap[id] else { continue }

                if let d = detail {
                    local[idx].types      = d.typeNames
                    local[idx].artworkURL = d.artworkURL
                    local[idx].spriteURL  = d.sprites.frontDefault
                }
                if let s = species {
                    local[idx].chineseName  = s.name(for: .chinese)
                    local[idx].englishName  = s.name(for: .english)
                    local[idx].japaneseName = s.name(for: .japanese)
                }

                if generation == loadGeneration, idx < allPokemon.count {
                    allPokemon[idx] = local[idx]
                    enrichedCount  += 1
                }
            }
        }

        regionCache[region] = local
    }
}
