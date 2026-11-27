import SwiftUI

@MainActor
class PokemonDetailViewModel: ObservableObject {
    @Published var detail:              PokemonDetail?
    @Published var species:             PokemonSpecies?
    @Published var evolutionChain:      EvolutionChainResponse?
    @Published var evolutionSpecies:    [Int: PokemonSpecies] = [:]
    @Published var abilityDetails:      [String: AbilityDetail] = [:]
    @Published var selectedVersionGroup: String?
    @Published var encounters:          [PokemonEncounterArea] = []
    @Published var moveDetails:         [String: MoveDetail] = [:]
    @Published var locationAreaNames:   [String: String] = [:]
    @Published var isLoading            = true
    @Published var isLoadingMoves       = false
    @Published var errorMessage:        String?

    // MARK: - Nested display types

    struct GenMoveEntry: Identifiable {
        let id: String
        let moveName: String
        let moveURL: String
        let level: Int

        var moveId: Int? {
            let parts = moveURL.split(separator: "/")
            return Int(parts.last ?? "")
        }
    }

    struct GenEncounterEntry: Identifiable {
        let id: String
        let locationName: String
        let versionName: String
        let method: String
        let minLevel: Int
        let maxLevel: Int
        let chance: Int
    }

    // MARK: - Computed

    var primaryType: PokemonTypeEnum? {
        guard let first = detail?.typeNames.first else { return nil }
        return PokemonTypeEnum(rawValue: first)
    }

    var headerColor: Color { primaryType?.color ?? Color(.systemGray4) }

    var availableVersionGroups: [String] {
        var vgs = Set<String>()
        if let detail = detail {
            for moveEntry in detail.moves {
                for vgd in moveEntry.versionGroupDetails {
                    vgs.insert(vgd.versionGroup.name)
                }
            }
        }
        for area in encounters {
            for vd in area.versionDetails {
                if let vg = GameGeneration.versionGroupName(forVersion: vd.version.name) {
                    vgs.insert(vg)
                }
            }
        }
        if let species = species {
            for entry in species.flavorTextEntries {
                if let vg = GameGeneration.versionGroupName(forVersion: entry.version.name) {
                    vgs.insert(vg)
                }
            }
        }
        return GameGeneration.allVersionGroupsOrdered.filter { vgs.contains($0) }
    }

    // MARK: - Language display helpers

    func displayName(language: AppLanguage = .chinese) -> String {
        species?.name(for: language) ?? detail?.name.capitalized ?? ""
    }

    func pokemonDescription(language: AppLanguage = .chinese) -> String? {
        guard let species = species else { return nil }
        if let vg = selectedVersionGroup {
            return species.flavorText(for: language, versionGroup: vg)
        }
        return species.flavorText(for: language)
    }

    func genus(language: AppLanguage = .chinese) -> String? {
        species?.genus(for: language)
    }

    func abilityDisplayName(_ englishName: String, language: AppLanguage = .chinese) -> String {
        abilityDetails[englishName]?.localizedName(for: language) ?? englishName.capitalized
    }

    func evolutionDisplayNames(for language: AppLanguage) -> [Int: String] {
        evolutionSpecies.mapValues { s in s.name(for: language) ?? s.name.capitalized }
    }

    func evolutionConditions(for language: AppLanguage) -> [Int: String] {
        guard let chain = evolutionChain?.chain else { return [:] }
        var result: [Int: String] = [:]
        buildConditions(chain: chain, result: &result, language: language)
        return result
    }

    private func buildConditions(chain: ChainLink, result: inout [Int: String], language: AppLanguage) {
        for next in chain.evolvesTo {
            if let detail = next.evolutionDetails.first {
                result[next.speciesID] = detail.conditionText(for: language)
            }
            buildConditions(chain: next, result: &result, language: language)
        }
    }

    func localizedMoveName(_ moveName: String, language: AppLanguage) -> String {
        if let d = moveDetails[moveName], let n = d.localizedName(for: language) { return n }
        return moveName.replacingOccurrences(of: "-", with: " ").capitalized
    }

    // MARK: - Version group filtering

    func movesForVersionGroup(_ vg: String) -> [MoveLearnMethod: [GenMoveEntry]] {
        guard let detail = detail else { return [:] }
        var seen = Set<String>()
        var result: [MoveLearnMethod: [GenMoveEntry]] = [:]
        for moveEntry in detail.moves {
            for vgd in moveEntry.versionGroupDetails {
                guard vgd.versionGroup.name == vg,
                      let method = vgd.learnMethod else { continue }
                let key = "\(moveEntry.move.name)-\(method.rawValue)"
                if seen.contains(key) { continue }
                seen.insert(key)
                if result[method] == nil { result[method] = [] }
                result[method]!.append(GenMoveEntry(
                    id: key,
                    moveName: moveEntry.move.name,
                    moveURL: moveEntry.move.url,
                    level: vgd.levelLearnedAt
                ))
            }
        }
        result[.levelUp]?.sort { $0.level < $1.level }
        return result
    }

    func encountersForVersionGroup(_ vg: String) -> [GenEncounterEntry] {
        let versions = GameGeneration.versionsForGroup(vg)
        var result: [GenEncounterEntry] = []
        var seen = Set<String>()
        for area in encounters {
            for vd in area.versionDetails {
                guard versions.contains(vd.version.name) else { continue }
                for ed in vd.encounterDetails {
                    let key = "\(area.locationArea.name)-\(ed.method.name)-\(ed.minLevel)-\(ed.maxLevel)"
                    if seen.contains(key) { continue }
                    seen.insert(key)
                    let locationName = locationAreaNames[area.locationArea.name]
                        ?? formatLocationName(area.locationArea.name)
                    result.append(GenEncounterEntry(
                        id: key,
                        locationName: locationName,
                        versionName: vd.version.name,
                        method: ed.method.name,
                        minLevel: ed.minLevel,
                        maxLevel: ed.maxLevel,
                        chance: ed.chance
                    ))
                }
            }
        }
        return result
    }

    private func formatLocationName(_ name: String) -> String {
        var s = name
        if s.hasSuffix("-area") { s = String(s.dropLast(5)) }
        return s.replacingOccurrences(of: "-", with: " ").capitalized
    }

    // MARK: - Load

    func load(id: Int, language: AppLanguage = .chinese) async {
        isLoading            = true
        errorMessage         = nil
        encounters           = []
        moveDetails          = [:]
        locationAreaNames    = [:]
        selectedVersionGroup = nil
        do {
            async let detailTask  = PokeAPIService.shared.fetchPokemon(id: id)
            async let speciesTask = PokeAPIService.shared.fetchPokemonSpecies(id: id)
            let (d, s) = try await (detailTask, speciesTask)
            self.detail  = d
            self.species = s
            isLoading = false

            async let evo           = loadEvolution(url: s.evolutionChain.url)
            async let abilities     = loadAbilityNames(for: d)
            async let encounterLoad = loadEncounters(pokemonId: id)
            _ = await (evo, abilities, encounterLoad)

            await loadLocationAreaNames(language: language)

            if let latestVG = availableVersionGroups.last {
                selectedVersionGroup = latestVG
                await loadMoveDetails(for: latestVG)
            }
        } catch {
            isLoading    = false
            errorMessage = error.localizedDescription
        }
    }

    func reloadForLanguage(_ language: AppLanguage) async {
        locationAreaNames = [:]
        await loadLocationAreaNames(language: language)
    }

    private func loadLocationAreaNames(language: AppLanguage) async {
        let areaAPINames = Set(encounters.map { $0.locationArea.name })
        guard !areaAPINames.isEmpty else { return }
        await withTaskGroup(of: (String, String?).self) { group in
            for areaName in areaAPINames {
                if locationAreaNames[areaName] != nil { continue }
                group.addTask {
                    let d = try? await PokeAPIService.shared.fetchLocationArea(name: areaName)
                    return (areaName, d?.localizedName(for: language))
                }
            }
            for await (name, localizedName) in group {
                if let n = localizedName { locationAreaNames[name] = n }
            }
        }
    }

    func selectVersionGroup(_ vg: String) async {
        selectedVersionGroup = vg
        isLoadingMoves = true
        await loadMoveDetails(for: vg)
        isLoadingMoves = false
    }

    private func loadEncounters(pokemonId: Int) async {
        if let enc = try? await PokeAPIService.shared.fetchEncounters(pokemonId: pokemonId) {
            encounters = enc
        }
    }

    private func loadMoveDetails(for vg: String) async {
        let movesInVG = movesForVersionGroup(vg).values.flatMap { $0 }
        let toFetch = movesInVG.filter { moveDetails[$0.moveName] == nil }
        guard !toFetch.isEmpty else { return }
        await withTaskGroup(of: (String, MoveDetail?).self) { group in
            for entry in toFetch {
                guard let moveId = entry.moveId else { continue }
                let name = entry.moveName
                group.addTask {
                    let d = try? await PokeAPIService.shared.fetchMove(id: moveId)
                    return (name, d)
                }
            }
            for await (name, d) in group {
                if let d { moveDetails[name] = d }
            }
        }
    }

    private func loadAbilityNames(for detail: PokemonDetail) async {
        await withTaskGroup(of: (String, AbilityDetail?).self) { group in
            for slot in detail.abilities {
                let name = slot.ability.name
                group.addTask {
                    let d = try? await PokeAPIService.shared.fetchAbility(name: name)
                    return (name, d)
                }
            }
            for await (name, d) in group {
                if let d { abilityDetails[name] = d }
            }
        }
    }

    private func loadEvolution(url: String) async {
        guard let chain = try? await PokeAPIService.shared.fetchEvolutionChain(url: url) else { return }
        evolutionChain = chain
        await loadEvolutionSpecies(chain: chain.chain)
    }

    private func loadEvolutionSpecies(chain: ChainLink) async {
        let id = chain.speciesID
        if let s = try? await PokeAPIService.shared.fetchPokemonSpecies(id: id) {
            evolutionSpecies[id] = s
        }
        for next in chain.evolvesTo {
            await loadEvolutionSpecies(chain: next)
        }
    }

    var evolutionSteps: [[Int]] {
        guard let chain = evolutionChain?.chain else { return [] }
        return flattenChain(chain)
    }

    private func flattenChain(_ link: ChainLink) -> [[Int]] {
        if link.evolvesTo.isEmpty { return [[link.speciesID]] }
        var result: [[Int]] = []
        for next in link.evolvesTo {
            result.append(contentsOf: flattenChain(next).map { [link.speciesID] + $0 })
        }
        return result
    }
}
