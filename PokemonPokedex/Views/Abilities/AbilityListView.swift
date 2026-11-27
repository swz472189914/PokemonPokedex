import SwiftUI

private struct AbilitySheetItem: Identifiable {
    let id = UUID()
    let name: String
}

struct AbilityListView: View {
    @StateObject private var vm = AbilityListViewModel()
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        let lang = langManager.current
        NavigationStack {
            AbilityListContent(vm: vm)
                .navigationTitle(L10n.abilitiesTitle(lang))
                .searchable(text: $vm.searchText, prompt: L10n.searchAbilities(lang))
        }
        .task { await vm.load(language: lang) }
        .onChange(of: langManager.current) {
            Task { await vm.refresh(language: langManager.current) }
        }
    }
}

// MARK: - Content (embeddable without NavigationStack)
struct AbilityListContent: View {
    @ObservedObject var vm: AbilityListViewModel
    @EnvironmentObject private var langManager: LanguageManager
    @State private var selectedAbility: AbilitySheetItem?

    var body: some View {
        Group {
            if vm.isLoading && vm.abilities.isEmpty {
                ProgressView(L10n.loadingAbilities(langManager.current))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let err = vm.errorMessage {
                errorView(message: err)
            } else {
                abilityList
            }
        }
    }

    private var abilityList: some View {
        List {
            if vm.isEnriching {
                HStack(spacing: 8) {
                    ProgressView(value: Double(vm.enrichedCount), total: Double(max(vm.totalCount, 1)))
                        .progressViewStyle(.linear)
                    Text("\(vm.enrichedCount)/\(vm.totalCount)")
                        .font(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .listRowSeparator(.hidden)
            }
            ForEach(vm.filteredAbilities) { ability in
                Button {
                    selectedAbility = AbilitySheetItem(name: ability.name)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ability.displayName)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            if let desc = ability.description {
                                Text(desc)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(3)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.plain)
        .sheet(item: $selectedAbility) { item in
            AbilityPokemonSheetView(
                abilityName: item.name,
                abilityDetail: nil,
                language: langManager.current
            )
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(message)
                .multilineTextAlignment(.center)
            Button(L10n.retry(langManager.current)) { Task { await vm.load(language: langManager.current) } }
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
