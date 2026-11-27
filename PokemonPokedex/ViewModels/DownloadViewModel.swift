import Foundation

@MainActor
final class DownloadViewModel: ObservableObject {
    enum DownloadState: Equatable {
        case idle
        case downloading(current: Int, total: Int)
        case done
        case failed(String)
    }

    @Published var downloadState: DownloadState = .idle
    @Published var storageSize: String = ""

    private var downloadTask: Task<Void, Never>?

    static let pokemonCount = 1025

    var isDownloading: Bool {
        if case .downloading = downloadState { return true }
        return false
    }

    var progress: Double {
        if case .downloading(let current, let total) = downloadState, total > 0 {
            return Double(current) / Double(total)
        }
        if case .done = downloadState { return 1.0 }
        return 0
    }

    func refreshStorageSize() {
        storageSize = LocalDataStore.shared.totalSizeString
    }

    func startDownload() {
        guard !isDownloading else { return }
        downloadTask = Task { await performDownload() }
    }

    func cancelDownload() {
        downloadTask?.cancel()
        downloadTask = nil
        downloadState = .idle
    }

    func clearLocalData() {
        LocalDataStore.shared.clearAll()
        refreshStorageSize()
        downloadState = .idle
    }

    private func performDownload() async {
        // 1025 detail + 1025 species
        let total = Self.pokemonCount * 2
        var completed = 0
        downloadState = .downloading(current: 0, total: total)

        do {
            _ = try await PokeAPIService.shared.fetchPokemonList(limit: Self.pokemonCount, offset: 0)

            let batchSize = 10
            for batchStart in stride(from: 1, through: Self.pokemonCount, by: batchSize) {
                try Task.checkCancellation()
                let batchEnd = min(batchStart + batchSize - 1, Self.pokemonCount)
                let ids = Array(batchStart...batchEnd)

                await withTaskGroup(of: Int.self) { group in
                    for id in ids {
                        group.addTask {
                            _ = try? await PokeAPIService.shared.fetchPokemon(id: id)
                            _ = try? await PokeAPIService.shared.fetchPokemonSpecies(id: id)
                            return 2
                        }
                    }
                    for await count in group {
                        completed += count
                        self.downloadState = .downloading(current: min(completed, total), total: total)
                    }
                }
            }

            downloadState = .done
            refreshStorageSize()
        } catch is CancellationError {
            downloadState = .idle
        } catch {
            downloadState = .failed(error.localizedDescription)
        }
    }
}
