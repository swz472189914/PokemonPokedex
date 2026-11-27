import Foundation

@MainActor
class AbilityPokemonViewModel: ObservableObject {

    struct Entry: Identifiable {
        let id: Int
        let name: String
        var displayName: String
        var spriteURL: String?
        var types: [String]
        let isHidden: Bool
    }

    @Published var normalEntries:        [Entry] = []
    @Published var hiddenEntries:        [Entry] = []
    @Published var isLoading            = true
    @Published var loadedCount          = 0
    @Published var totalCount           = 0
    @Published var fetchedAbilityDetail: AbilityDetail?

    func load(abilityName: String, language: AppLanguage) async {
        isLoading            = true
        normalEntries        = []
        hiddenEntries        = []
        loadedCount          = 0
        totalCount           = 0
        fetchedAbilityDetail = nil

        guard let ability = try? await PokeAPIService.shared.fetchAbility(name: abilityName) else {
            isLoading = false
            return
        }
        fetchedAbilityDetail = ability
        totalCount = ability.pokemon.count

        var allEntries: [Entry] = []

        await withTaskGroup(of: Entry?.self) { group in
            for slot in ability.pokemon {
                group.addTask {
                    guard let pokemonID = slot.pokemon.url
                        .split(separator: "/")
                        .compactMap({ Int($0) })
                        .last,
                          let detail = try? await PokeAPIService.shared.fetchPokemon(id: pokemonID)
                    else { return nil }

                    let speciesID = detail.species.url
                        .split(separator: "/")
                        .compactMap({ Int($0) })
                        .last
                    var localizedName: String?
                    if let sid = speciesID,
                       let species = try? await PokeAPIService.shared.fetchPokemonSpecies(id: sid) {
                        localizedName = species.name(for: language)
                    }
                    let displayName = localizedName
                        ?? slot.pokemon.name.split(separator: "-").map { $0.capitalized }.joined(separator: " ")

                    return Entry(
                        id: pokemonID,
                        name: slot.pokemon.name,
                        displayName: displayName,
                        spriteURL: detail.sprites.artworkURL ?? detail.sprites.frontDefault,
                        types: detail.typeNames,
                        isHidden: slot.isHidden
                    )
                }
            }

            for await entry in group {
                if Task.isCancelled { break }
                loadedCount += 1
                if let e = entry { allEntries.append(e) }
            }
        }

        allEntries.sort { $0.id < $1.id }
        normalEntries = allEntries.filter { !$0.isHidden }
        hiddenEntries = allEntries.filter { $0.isHidden }
        isLoading = false
    }
}
