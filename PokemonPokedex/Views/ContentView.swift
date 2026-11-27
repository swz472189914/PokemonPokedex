import SwiftUI

struct ContentView: View {
    @StateObject private var listVM      = PokemonListViewModel()
    @StateObject private var langManager = LanguageManager()
    @AppStorage("appearanceMode") private var appearanceMode: Int = 0
    @AppStorage("themeType") private var themeType: String = ""

    private var preferredColorScheme: ColorScheme? {
        switch appearanceMode {
        case 1: return .light
        case 2: return .dark
        default: return nil
        }
    }

    var body: some View {
        let lang = langManager.current
        let tabs = TabView {
            NavigationStack {
                PokemonListView()
                    .environmentObject(listVM)
            }
            .task { await listVM.loadAll() }
            .tabItem { Label(L10n.tabPokedex(lang), systemImage: "square.grid.2x2.fill") }

            ReferenceView()
                .tabItem { Label(L10n.tabReference(lang), systemImage: "books.vertical.fill") }

            SettingsView()
                .tabItem { Label(L10n.tabSettings(lang), systemImage: "gearshape.fill") }
        }
        .environmentObject(langManager)
        .preferredColorScheme(preferredColorScheme)

        if let color = PokemonTypeEnum(rawValue: themeType)?.color {
            tabs.tint(color)
        } else {
            tabs
        }
    }
}

#Preview {
    ContentView()
}
