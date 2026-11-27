import SwiftUI

@MainActor
class AbilityListViewModel: ObservableObject {
    @Published var abilities:     [AbilitySummary] = []
    @Published var isLoading      = true
    @Published var errorMessage:  String?
    @Published var searchText     = ""
    @Published var enrichedCount  = 0

    var filteredAbilities: [AbilitySummary] {
        guard !searchText.isEmpty else { return abilities }
        let q = searchText.lowercased()
        return abilities.filter {
            $0.name.lowercased().contains(q)
                || ($0.localizedName?.lowercased().contains(q) ?? false)
        }
    }

    var totalCount:  Int  { abilities.count }
    var isEnriching: Bool { enrichedCount < totalCount && !isLoading }

    func load(language: AppLanguage = .chinese) async {
        guard abilities.isEmpty else { return }
        isLoading    = true
        errorMessage = nil
        do {
            let list = try await PokeAPIService.shared.fetchAbilityList(limit: 400)
            abilities = list.results.compactMap { item -> AbilitySummary? in
                let parts = item.url.split(separator: "/")
                guard let id = Int(parts.last ?? "") else { return nil }
                return AbilitySummary(id: id, name: item.name)
            }
            isLoading = false
            await enrichInBackground(language: language)
        } catch {
            isLoading    = false
            errorMessage = error.localizedDescription
        }
    }

    func refresh(language: AppLanguage) async {
        for i in abilities.indices {
            if let detail = try? await PokeAPIService.shared.fetchAbility(name: abilities[i].name) {
                abilities[i].localizedName = detail.localizedName(for: language)
                abilities[i].description   = detail.localizedDescription(for: language)
            }
        }
    }

    private func enrichInBackground(language: AppLanguage) async {
        var local = abilities
        await withTaskGroup(of: (Int, AbilityDetail?).self) { group in
            for (idx, summary) in local.enumerated() {
                group.addTask {
                    let d = try? await PokeAPIService.shared.fetchAbility(name: summary.name)
                    return (idx, d)
                }
            }
            for await (idx, detail) in group {
                if let d = detail {
                    local[idx].localizedName = d.localizedName(for: language)
                    local[idx].description   = d.localizedDescription(for: language)
                }
                if idx < abilities.count {
                    abilities[idx] = local[idx]
                    enrichedCount += 1
                }
            }
        }
    }
}
