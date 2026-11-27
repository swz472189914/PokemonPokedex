import SwiftUI

@MainActor
class MoveListViewModel: ObservableObject {
    @Published var moves:         [MoveSummary] = []
    @Published var moveDetails:   [Int: MoveDetail] = [:]
    @Published var isLoading      = true
    @Published var errorMessage:  String?
    @Published var searchText     = ""
    @Published var selectedType:  String? = nil
    @Published var selectedCategory: String? = nil
    @Published var enrichedCount  = 0

    var filteredMoves: [MoveSummary] {
        var result = moves
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(q)
                    || ($0.localizedName?.lowercased().contains(q) ?? false)
            }
        }
        if let type = selectedType {
            result = result.filter { $0.typeName == type }
        }
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        return result
    }

    var totalCount:  Int  { moves.count }
    var isEnriching: Bool { enrichedCount < totalCount && !isLoading }

    func load(language: AppLanguage = .chinese) async {
        guard moves.isEmpty else { return }
        isLoading    = true
        errorMessage = nil
        do {
            let list = try await PokeAPIService.shared.fetchMoveList(limit: 1000)
            moves = list.results.compactMap { item -> MoveSummary? in
                let parts = item.url.split(separator: "/")
                guard let id = Int(parts.last ?? "") else { return nil }
                return MoveSummary(id: id, name: item.name)
            }
            isLoading = false
            await enrichInBackground(language: language)
        } catch {
            isLoading    = false
            errorMessage = error.localizedDescription
        }
    }

    private func enrichInBackground(language: AppLanguage) async {
        var local = moves
        await withTaskGroup(of: (Int, MoveDetail?).self) { group in
            for (idx, summary) in local.enumerated() {
                group.addTask {
                    let d = try? await PokeAPIService.shared.fetchMove(id: summary.id)
                    return (idx, d)
                }
            }
            for await (idx, detail) in group {
                if let d = detail {
                    local[idx].localizedName = d.localizedName(for: language)
                    local[idx].typeName      = d.type.name
                    local[idx].category      = d.damageClass.name
                    local[idx].power         = d.power
                    local[idx].accuracy      = d.accuracy
                    local[idx].description   = d.localizedDescription(for: language)
                    moveDetails[d.id]        = d
                }
                if idx < moves.count {
                    moves[idx] = local[idx]
                    enrichedCount += 1
                }
            }
        }
    }
}
