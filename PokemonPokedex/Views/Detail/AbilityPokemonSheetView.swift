import SwiftUI

struct AbilityPokemonSheetView: View {
    let abilityName: String
    let abilityDetail: AbilityDetail?
    let language: AppLanguage

    @StateObject private var vm = AbilityPokemonViewModel()
    @Environment(\.dismiss) private var dismiss

    private var effectiveDetail: AbilityDetail? { abilityDetail ?? vm.fetchedAbilityDetail }

    private var localizedName: String {
        effectiveDetail?.localizedName(for: language)
            ?? abilityName.split(separator: "-").map { $0.capitalized }.joined(separator: " ")
    }

    var body: some View {
        NavigationStack {
            List {
                if let desc = effectiveDetail?.localizedDescription(for: language) {
                    Section {
                        Text(desc)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                if vm.isLoading {
                    Section {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text(L10n.loadingProgress(language, loaded: vm.loadedCount, total: vm.totalCount))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .listRowSeparator(.hidden)
                    }
                } else if vm.normalEntries.isEmpty && vm.hiddenEntries.isEmpty {
                    Section {
                        Text(L10n.noData(language))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .listRowSeparator(.hidden)
                    }
                }

                if !vm.normalEntries.isEmpty {
                    Section(header: Text(L10n.normalAbility(language))) {
                        ForEach(vm.normalEntries) { entry in
                            NavigationLink(value: entry.id) {
                                pokemonRow(entry)
                            }
                        }
                    }
                }

                if !vm.hiddenEntries.isEmpty {
                    Section(header: Text(L10n.hiddenAbility(language))) {
                        ForEach(vm.hiddenEntries) { entry in
                            NavigationLink(value: entry.id) {
                                pokemonRow(entry)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(localizedName)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Int.self) { id in
                PokemonDetailView(pokemonID: id)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.secondary)
                            .font(.title3)
                    }
                }
            }
        }
        .task(id: abilityName) {
            await vm.load(abilityName: abilityName, language: language)
        }
    }

    private func pokemonRow(_ entry: AbilityPokemonViewModel.Entry) -> some View {
        HStack(spacing: 10) {
            CachedAsyncImage(url: entry.spriteURL.flatMap(URL.init)) { img in
                img.resizable().scaledToFit()
            } placeholder: {
                Color(.systemGray5)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(entry.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 4) {
                    ForEach(entry.types, id: \.self) { typeName in
                        TypeBadgeView(typeName: typeName, style: .small)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }
}
