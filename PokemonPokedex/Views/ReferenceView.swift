import SwiftUI

struct ReferenceView: View {
    @StateObject private var moveVM    = MoveListViewModel()
    @StateObject private var abilityVM = AbilityListViewModel()
    @StateObject private var itemVM    = ItemListViewModel()
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        let lang = langManager.current
        NavigationStack {
            List {
                NavigationLink {
                    MovesPage(vm: moveVM)
                } label: {
                    Label(L10n.tabMoves(lang), systemImage: "bolt.fill")
                }

                NavigationLink {
                    AbilitiesPage(vm: abilityVM)
                } label: {
                    Label(L10n.tabAbilities(lang), systemImage: "sparkles")
                }

                NavigationLink {
                    ItemsPage(vm: itemVM)
                } label: {
                    Label(L10n.tabItems(lang), systemImage: "bag.fill")
                }
            }
            .navigationTitle(L10n.referenceTitle(lang))
            .navigationBarTitleDisplayMode(.large)
        }
        .task {
            async let m: () = moveVM.load(language: lang)
            async let a: () = abilityVM.load(language: lang)
            async let i: () = itemVM.load(language: lang)
            _ = await (m, a, i)
        }
        .onChange(of: langManager.current) {
            Task {
                async let a: () = abilityVM.refresh(language: langManager.current)
                async let i: () = itemVM.reloadForLanguage(langManager.current)
                _ = await (a, i)
            }
        }
    }
}

// MARK: - Destination pages

private struct MovesPage: View {
    @ObservedObject var vm: MoveListViewModel
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        MoveListContent(vm: vm)
            .navigationTitle(L10n.movesTitle(langManager.current))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .searchable(text: $vm.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: L10n.searchMoves(langManager.current))
    }
}

private struct AbilitiesPage: View {
    @ObservedObject var vm: AbilityListViewModel
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        AbilityListContent(vm: vm)
            .navigationTitle(L10n.abilitiesTitle(langManager.current))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .searchable(text: $vm.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: L10n.searchAbilities(langManager.current))
    }
}

private struct ItemsPage: View {
    @ObservedObject var vm: ItemListViewModel
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        ItemListContent(vm: vm)
            .navigationTitle(L10n.itemsTitle(langManager.current))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .searchable(text: $vm.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: L10n.searchItems(langManager.current))
    }
}
