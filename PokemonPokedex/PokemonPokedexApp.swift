import SwiftUI

@main
struct PokemonPokedexApp: App {
    init() {
        // Clear URLCache once after the ItemDetail model was updated to fix cost/sprites optionality.
        // The key bumps each time the model changes in an incompatible way.
        let cacheVersionKey = "urlCacheVersion"
        let currentVersion = 2
        if UserDefaults.standard.integer(forKey: cacheVersionKey) < currentVersion {
            Task { await PokeAPIService.shared.clearCache() }
            UserDefaults.standard.set(currentVersion, forKey: cacheVersionKey)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
