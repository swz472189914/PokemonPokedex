import SwiftUI

// MARK: - Layout enum

enum PokedexLayout: String, CaseIterable {
    case card      = "card"
    case list      = "list"
    case imageOnly = "imageOnly"

    var icon: String {
        switch self {
        case .card:      return "square.grid.2x2"
        case .list:      return "list.bullet"
        case .imageOnly: return "photo.on.rectangle"
        }
    }

    func label(for lang: AppLanguage) -> String {
        switch self {
        case .card:      return L10n.layoutCards(lang)
        case .list:      return L10n.layoutList(lang)
        case .imageOnly: return L10n.layoutQuick(lang)
        }
    }
}

// MARK: - PokemonListView

struct PokemonListView: View {
    @EnvironmentObject private var vm: PokemonListViewModel
    @EnvironmentObject private var langManager: LanguageManager
    @State private var showRegionPicker = false
    @AppStorage("pokedexLayout") private var layout: PokedexLayout = .card

    var body: some View {
        let lang = langManager.current
        VStack(spacing: 0) {
            typeFilterBar
                .padding(.horizontal)
                .padding(.vertical, 6)
            Divider()

            if vm.isLoading && vm.allPokemon.isEmpty {
                loadingPlaceholder
            } else if let err = vm.errorMessage {
                errorView(message: err)
            } else {
                pokemonContent
            }
        }
        .navigationTitle(L10n.pokedexTitle(lang, region: vm.selectedRegion.name(for: lang)))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $vm.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: L10n.searchPokemon(lang))
        .navigationDestination(for: Int.self) { id in
            PokemonDetailView(pokemonID: id)
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Button { showRegionPicker = true } label: {
                    HStack(spacing: 4) {
                        Text(L10n.pokedexTitle(lang, region: vm.selectedRegion.name(for: lang)))
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Image(systemName: "chevron.down")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .sheet(isPresented: $showRegionPicker) {
            RegionPickerSheet(
                selectedRegion: vm.selectedRegion,
                language: lang
            ) { region in
                Task { await vm.switchRegion(region) }
            }
        }
    }

    // MARK: - Type Filter

    private var typeFilterBar: some View {
        let lang = langManager.current
        return HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    typeChip(label: L10n.allTypes(lang), typeName: nil)
                    ForEach(PokemonTypeEnum.allCases, id: \.self) { t in
                        typeChip(label: t.name(for: lang), typeName: t.rawValue)
                    }
                }
            }
            Divider()
                .frame(height: 20)
                .padding(.horizontal, 8)
            Menu {
                ForEach(PokedexLayout.allCases, id: \.rawValue) { l in
                    Button { layout = l } label: {
                        Label(l.label(for: lang), systemImage: l.icon)
                    }
                }
            } label: {
                Image(systemName: layout.icon)
                    .font(.system(size: 15))
            }
        }
    }

    private func typeChip(label: String, typeName: String?) -> some View {
        let isSelected = vm.selectedType == typeName
        return Button {
            vm.selectedType = typeName
        } label: {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    isSelected
                        ? (typeName.flatMap { PokemonTypeEnum(rawValue: $0)?.color } ?? Color.accentColor)
                        : Color(.systemGray5)
                )
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var pokemonContent: some View {
        let lang = langManager.current
        ScrollViewReader { proxy in
            ScrollView {
                Color.clear.frame(height: 0).id("top")

                if vm.isEnriching {
                    enrichingProgress
                        .padding(.horizontal)
                        .padding(.top, 8)
                }

                let filtered = vm.filteredPokemon(language: lang)
                if filtered.isEmpty {
                    Text(L10n.noPokemonFound(lang))
                        .foregroundStyle(.secondary)
                        .padding(.top, 60)
                        .frame(maxWidth: .infinity)
                } else {
                    switch layout {
                    case .card:
                        LazyVGrid(
                            columns: [GridItem(.flexible()), GridItem(.flexible())],
                            spacing: 12
                        ) {
                            ForEach(filtered) { summary in
                                NavigationLink(value: summary.id) {
                                    PokemonCardView(summary: summary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)

                    case .list:
                        LazyVStack(spacing: 0) {
                            ForEach(filtered) { summary in
                                NavigationLink(value: summary.id) {
                                    PokemonListRowView(summary: summary)
                                }
                                .buttonStyle(.plain)
                                Divider().padding(.leading, 72)
                            }
                        }

                    case .imageOnly:
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: 6),
                            spacing: 1
                        ) {
                            ForEach(filtered) { summary in
                                NavigationLink(value: summary.id) {
                                    PokemonImageCellView(summary: summary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .onChange(of: vm.selectedType)   { proxy.scrollTo("top", anchor: .top) }
            .onChange(of: vm.selectedRegion) { proxy.scrollTo("top", anchor: .top) }
            .onChange(of: layout)            { proxy.scrollTo("top", anchor: .top) }
        }
    }

    // MARK: - Progress banner

    private var enrichingProgress: some View {
        HStack(spacing: 8) {
            ProgressView(value: Double(vm.enrichedCount), total: Double(max(vm.totalCount, 1)))
                .progressViewStyle(.linear)
                .tint(vm.selectedRegion.accentColor)
            Text("\(vm.enrichedCount)/\(vm.totalCount)")
                .font(.caption2)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Loading / Error

    private var loadingPlaceholder: some View {
        let lang = langManager.current
        return VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.4)
            Text(L10n.loadingPokedex(lang, region: vm.selectedRegion.name(for: lang)))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(message)
                .multilineTextAlignment(.center)
            Button(L10n.retry(langManager.current)) { Task { await vm.loadAll() } }
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - List Row

struct PokemonListRowView: View {
    let summary: PokemonSummary
    @EnvironmentObject private var langManager: LanguageManager

    private var numberText: String {
        if let regional = summary.regionalNumber {
            return String(format: "#%03d", regional)
        }
        return summary.numberText
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(numberText)
                .font(.caption2)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)

            Group {
                if let urlStr = summary.artworkURL ?? summary.spriteURL,
                   let url = URL(string: urlStr) {
                    CachedAsyncImage(url: url) { img in
                        img.resizable().scaledToFit()
                    } placeholder: {
                        Color(.systemGray5).clipShape(Circle())
                    }
                } else {
                    Color(.systemGray5).clipShape(Circle())
                }
            }
            .frame(width: 44, height: 44)

            Text(summary.displayName(for: langManager.current))
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(1)

            Spacer()

            HStack(spacing: 4) {
                ForEach(summary.types, id: \.self) { typeName in
                    TypeBadgeView(typeName: typeName, style: .small)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

// MARK: - Image Cell

struct PokemonImageCellView: View {
    let summary: PokemonSummary

    var body: some View {
        Group {
            if let urlStr = summary.artworkURL ?? summary.spriteURL,
               let url = URL(string: urlStr) {
                CachedAsyncImage(url: url) { img in
                    img.resizable().scaledToFit().padding(6)
                } placeholder: {
                    Color.clear
                }
            } else {
                Color.clear
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

// MARK: - Region Picker Sheet

struct RegionPickerSheet: View {
    let selectedRegion: PokedexRegion
    let language: AppLanguage
    let onSelect: (PokedexRegion) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(PokedexRegion.allCases) { region in
                    regionRow(region)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(L10n.selectPokedex(language))
            .navigationBarTitleDisplayMode(.inline)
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
    }

    private func regionRow(_ region: PokedexRegion) -> some View {
        let isSelected = selectedRegion == region
        return Button {
            onSelect(region)
            dismiss()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(region.accentColor)
                        .frame(width: 50, height: 50)
                    Text(region.name(for: language))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.4)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(4)
                }

                Text(L10n.pokedexTitle(language, region: region.name(for: language)))
                    .foregroundStyle(.primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.blue)
                        .font(.title3)
                } else {
                    Circle()
                        .strokeBorder(Color(.separator), lineWidth: 1.5)
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
