import SwiftUI

@MainActor
class ItemListViewModel: ObservableObject {
    @Published var items:           [ItemSummary] = []
    @Published var isLoading        = true
    @Published var errorMessage:    String?
    @Published var searchText       = ""
    @Published var selectedCategory: String? = nil
    @Published var enrichedCount    = 0

    private var language: AppLanguage = .chinese
    private var loadedLanguage: AppLanguage?

    var totalCount:  Int  { items.count }
    var isEnriching: Bool { enrichedCount < totalCount && !isLoading }

    var availableCategories: [String] { ItemSummary.pocketOrder }

    var filteredItems: [ItemSummary] {
        var result = items
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(q)
                    || ($0.localizedName?.lowercased().contains(q) ?? false)
            }
        }
        if let cat = selectedCategory {
            result = result.filter { $0.pocket == cat }
        }
        return result
    }

    func load(language: AppLanguage = .chinese) async {
        if !items.isEmpty {
            if loadedLanguage != language {
                await reloadForLanguage(language)
            }
            return
        }
        self.language       = language
        self.loadedLanguage = language
        isLoading           = true
        errorMessage        = nil

        do {
            let list = try await PokeAPIService.shared.fetchItemList(limit: 2500)
            items = list.results.compactMap { item in
                let parts = item.url.split(separator: "/")
                guard let id = Int(parts.last ?? "") else { return nil }
                return ItemSummary(id: id, name: item.name)
            }
            isLoading = false
            await enrichInBackground(from: 0, to: items.count, language: language)
        } catch {
            isLoading    = false
            errorMessage = error.localizedDescription
        }
    }

    func reloadForLanguage(_ language: AppLanguage) async {
        guard !items.isEmpty else { return }
        self.language       = language
        self.loadedLanguage = language
        enrichedCount       = 0
        await enrichInBackground(from: 0, to: items.count, language: language)
    }

    private func enrichInBackground(from startIdx: Int, to endIdx: Int, language: AppLanguage) async {
        let batchSize = 50
        var idx = startIdx
        while idx < endIdx {
            let batchEnd = min(idx + batchSize, endIdx)
            await withTaskGroup(of: (Int, ItemDetail?).self) { group in
                for i in idx..<batchEnd {
                    let id = items[i].id
                    group.addTask {
                        let d = try? await PokeAPIService.shared.fetchItem(id: id)
                        return (i, d)
                    }
                }
                for await (i, detail) in group {
                    if i < items.count, let d = detail {
                        items[i].localizedName = d.localizedName(for: language)
                        items[i].spriteURL     = d.sprites?.defaultSprite
                        items[i].description   = d.localizedDescription(for: language)
                        items[i].category      = d.category.name
                    }
                    enrichedCount += 1
                }
            }
            idx = batchEnd
        }
    }
}
