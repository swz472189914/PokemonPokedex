import Foundation

@MainActor
class MoveLearnerViewModel: ObservableObject {

    struct Entry: Identifiable {
        let id: Int
        let name: String
        var displayName: String
        var spriteURL: String?
        var types: [String]
        var level: Int
        var method: MoveLearnMethod
    }

    @Published var groups: [(method: MoveLearnMethod, entries: [Entry])] = []
    @Published var isLoading = true
    @Published var loadedCount = 0
    @Published var totalCount = 0
    @Published var expandedMethods: Set<MoveLearnMethod> = []
    @Published var fetchedMoveDetail: MoveDetail?

    func load(moveName: String, versionGroup: String?, language: AppLanguage) async {
        isLoading = true
        groups = []
        loadedCount = 0
        totalCount = 0
        expandedMethods = []
        fetchedMoveDetail = nil

        guard let move = try? await PokeAPIService.shared.fetchMoveByName(moveName) else {
            isLoading = false
            return
        }
        fetchedMoveDetail = move

        let learners = move.learnedByPokemon
        totalCount = learners.count

        var allEntries: [Entry] = []

        await withTaskGroup(of: Entry?.self) { group in
            for learner in learners {
                group.addTask {
                    guard let pokemonID = learner.url
                        .split(separator: "/")
                        .compactMap({ Int($0) })
                        .last,
                          let detail = try? await PokeAPIService.shared.fetchPokemon(id: pokemonID),
                          let moveEntry = detail.moves.first(where: { $0.move.name == moveName })
                    else { return nil }

                    let vgDetails: [PokemonMoveVersionDetail]
                    if let vg = versionGroup {
                        vgDetails = moveEntry.versionGroupDetails.filter { $0.versionGroup.name == vg }
                    } else {
                        vgDetails = moveEntry.versionGroupDetails
                    }

                    guard let vgDetail = vgDetails.first,
                          let method = vgDetail.learnMethod else { return nil }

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
                        ?? learner.name.split(separator: "-").map { $0.capitalized }.joined(separator: " ")

                    return Entry(
                        id: pokemonID,
                        name: learner.name,
                        displayName: displayName,
                        spriteURL: detail.sprites.artworkURL ?? detail.sprites.frontDefault,
                        types: detail.typeNames,
                        level: vgDetail.levelLearnedAt,
                        method: method
                    )
                }
            }

            for await entry in group {
                if Task.isCancelled { break }
                loadedCount += 1
                if let e = entry { allEntries.append(e) }
            }
        }

        let orderedMethods: [MoveLearnMethod] = [.levelUp, .machine, .egg, .tutor, .reminder, .train]
        var grouped: [MoveLearnMethod: [Entry]] = [:]
        for entry in allEntries {
            grouped[entry.method, default: []].append(entry)
        }
        for key in grouped.keys {
            grouped[key]?.sort {
                if $0.level != $1.level { return $0.level < $1.level }
                return $0.id < $1.id
            }
        }

        groups = orderedMethods.compactMap { method in
            guard let entries = grouped[method], !entries.isEmpty else { return nil }
            return (method: method, entries: entries)
        }

        if let first = groups.first?.method {
            expandedMethods = [first]
        }

        isLoading = false
    }
}
