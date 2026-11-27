import SwiftUI

// Sheet state lives OUTSIDE LazyVGrid to avoid lazy-recreation wiping the state
private struct BasicInfoSection: View {
    private struct AbilityItem: Identifiable { let id = UUID(); let name: String }

    let detail: PokemonDetail
    let species: PokemonSpecies?
    let abilityDisplayNames: [String: String]
    let language: AppLanguage

    @State private var selectedAbility: AbilityItem?

    var body: some View {
        SectionCard(title: L10n.sectionBasicInfo(language)) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                // 1. 身高
                infoCell(title: L10n.statHeight(language), value: String(format: "%.1f m", Double(detail.height) / 10))
                // 2. 体重
                infoCell(title: L10n.statWeight(language), value: String(format: "%.1f kg", Double(detail.weight) / 10))

                // 3. 特性
                let normalSlots = detail.abilities.filter { !$0.isHidden }
                if !normalSlots.isEmpty {
                    VStack(spacing: 2) {
                        Text(L10n.abilityLabel(language)).font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 6) {
                            ForEach(Array(normalSlots.enumerated()), id: \.offset) { i, slot in
                                if i > 0 { Text("/").font(.subheadline).foregroundStyle(.secondary) }
                                Button {
                                    selectedAbility = AbilityItem(name: slot.ability.name)
                                } label: {
                                    Text(abilityDisplayNames[slot.ability.name] ?? slot.ability.name)
                                        .font(.subheadline).fontWeight(.semibold).multilineTextAlignment(.center)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // 4. 隐藏特性
                if let hidden = detail.abilities.first(where: { $0.isHidden }) {
                    tappableCell(
                        title: L10n.hiddenAbilityLabel(language),
                        value: abilityDisplayNames[hidden.ability.name] ?? hidden.ability.name,
                        abilityName: hidden.ability.name
                    )
                }

                if let species {
                    // 5. 捕获率
                    infoCell(title: L10n.statCaptureRate(language), value: "\(species.captureRate) / 255")
                    // 6. 性别比例
                    infoCell(title: L10n.statGenderRatio(language), value: genderText(species.genderRate))
                    // 7. 蛋群
                    if !species.eggGroups.isEmpty {
                        let egText = species.eggGroups
                            .map { L10n.eggGroupName($0.name, language) }
                            .joined(separator: " / ")
                        infoCell(title: L10n.statEggGroups(language), value: egText)
                    }
                    // 8. 孵化周期
                    if let hc = species.hatchCounter {
                        infoCell(title: L10n.statHatchSteps(language),
                                 value: "\((hc + 1) * 255) \(L10n.stepsUnit(language))")
                    }
                }

                // 9. 基础经验
                infoCell(title: L10n.statBaseExp(language), value: detail.baseExperience.map { "\($0)" } ?? "—")

                // 10. 获得努力值
                let evs = detail.stats.filter { $0.effort > 0 }
                if !evs.isEmpty {
                    let evText = evs.map { "\(L10n.evStatName($0.stat.name, language)) +\($0.effort)" }.joined(separator: " / ")
                    infoCell(title: L10n.statEVYield(language), value: evText)
                }
            }
        }
        .sheet(item: $selectedAbility) { item in
            AbilityPokemonSheetView(abilityName: item.name, abilityDetail: nil, language: language)
        }
    }

    private func genderText(_ rate: Int) -> String {
        if rate == -1 { return L10n.genderless(language) }
        if rate == 0  { return "♂ 100%" }
        if rate == 8  { return "♀ 100%" }
        let f = Double(rate) / 8.0 * 100
        return String(format: "♂ %.1f%% ♀ %.1f%%", 100 - f, f)
    }

    private func infoCell(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.subheadline).fontWeight(.semibold).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func tappableCell(title: String, value: String, abilityName: String) -> some View {
        Button {
            selectedAbility = AbilityItem(name: abilityName)
        } label: {
            VStack(spacing: 2) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.subheadline).fontWeight(.semibold).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct PokemonDetailView: View {
    let pokemonID: Int
    @StateObject private var vm = PokemonDetailViewModel()
    @EnvironmentObject private var langManager: LanguageManager
    @Environment(\.colorScheme) private var colorScheme
    @State private var showVersionPicker = false
    @State private var showShiny = false
    @State private var selectedTab: DetailTab = .basic
    @State private var artworkImage: UIImage?
    @State private var shinyArtworkImage: UIImage?

    private enum DetailTab { case basic, moves, encounters }

    var body: some View {
        let lang = langManager.current
        let isLoaded = vm.detail != nil
        Group {
            if vm.isLoading {
                ProgressView(L10n.loading(lang))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let err = vm.errorMessage {
                errorView(message: err)
            } else if let detail = vm.detail {
                contentView(detail: detail)
            }
        }
        .navigationTitle(vm.displayName(language: lang))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !vm.availableVersionGroups.isEmpty,
                   let vg = vm.selectedVersionGroup {
                    Button {
                        showVersionPicker = true
                    } label: {
                        Image("vg_\(vg)")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .sheet(isPresented: $showVersionPicker) {
            VersionPickerSheet(
                availableVersionGroups: Set(vm.availableVersionGroups),
                selectedVersionGroup: vm.selectedVersionGroup,
                language: lang
            ) { vg in
                Task { await vm.selectVersionGroup(vg) }
            }
        }
        .toolbarBackground(vm.headerColor, for: .navigationBar)
        .toolbarBackground(isLoaded ? .visible : .hidden, for: .navigationBar)
        .toolbarColorScheme(isLoaded ? .dark : nil, for: .navigationBar)
        .task { await vm.load(id: pokemonID, language: lang) }
        .task(id: vm.detail?.id) { await loadArtworks() }
        .onChange(of: langManager.current) {
            Task { await vm.reloadForLanguage(langManager.current) }
        }
    }

    private func loadArtworks() async {
        guard let detail = vm.detail else { return }
        async let n: UIImage? = {
            guard let u = detail.artworkURL.flatMap(URL.init) else { return nil }
            return await ImageCache.shared.image(for: u)?.trimmingTransparentEdges()
        }()
        async let s: UIImage? = {
            guard let u = (detail.shinyArtworkURL ?? detail.artworkURL).flatMap(URL.init) else { return nil }
            return await ImageCache.shared.image(for: u)?.trimmingTransparentEdges()
        }()
        artworkImage      = await n
        shinyArtworkImage = await s
    }

    private var topBarInset: CGFloat {
        let windowTop = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?
            .safeAreaInsets.top ?? 59
        let navBarHeight: CGFloat = {
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = scene.windows.first(where: { $0.isKeyWindow }),
               let nav = findNavController(window.rootViewController) {
                let h = nav.navigationBar.frame.height
                print("🔍 navBar.frame=\(nav.navigationBar.frame), window.safeAreaInsets.top=\(windowTop), inset=\(windowTop + h)")
                return h
            }
            return 44
        }()
        return windowTop + navBarHeight
    }

    private func findNavController(_ vc: UIViewController?) -> UINavigationController? {
        guard let vc else { return nil }
        if let nav = vc as? UINavigationController { return nav }
        if let tab = vc as? UITabBarController {
            return findNavController(tab.selectedViewController)
        }
        for child in vc.children {
            if let found = findNavController(child) { return found }
        }
        return nil
    }

    // MARK: - Content
    private func contentView(detail: PokemonDetail) -> some View {
        let lang = langManager.current
        return TabView(selection: $selectedTab) {
            ScrollView {
                VStack(spacing: 0) {
                    headerSection(detail: detail)
                    basicContent(detail: detail)
                }
            }
            .ignoresSafeArea(edges: .top)
            .tabItem { Label(L10n.detailTabInfo(lang), systemImage: "info.circle.fill") }
            .tag(DetailTab.basic)

            ScrollView {
                VStack(spacing: 0) {
                    headerSection(detail: detail)
                    movesContent()
                }
            }
            .ignoresSafeArea(edges: .top)
            .tabItem { Label(L10n.detailTabMoves(lang), systemImage: "bolt.fill") }
            .tag(DetailTab.moves)

            ScrollView {
                VStack(spacing: 0) {
                    headerSection(detail: detail)
                    encountersContent()
                }
            }
            .ignoresSafeArea(edges: .top)
            .tabItem { Label(L10n.detailTabEncounters(lang), systemImage: "map") }
            .tag(DetailTab.encounters)
        }
        .tint(vm.headerColor)
    }

    @ViewBuilder
    private func basicContent(detail: PokemonDetail) -> some View {
        let lang = langManager.current
        VStack(spacing: 20) {
            if let desc = vm.pokemonDescription(language: lang) {
                descriptionSection(text: desc)
            }
            infoSection(detail: detail)
            statsSection(detail: detail)
            if !vm.evolutionSteps.isEmpty {
                evolutionSection()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }

    @ViewBuilder
    private func encountersContent() -> some View {
        let lang = langManager.current
        VStack(spacing: 20) {
            if let vg = vm.selectedVersionGroup {
                let encounters = vm.encountersForVersionGroup(vg)
                if !encounters.isEmpty {
                    PokemonEncounterSectionView(encounters: encounters, language: lang)
                } else {
                    Text(L10n.noEncountersForVersion(lang))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 40)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }

    @ViewBuilder
    private func movesContent() -> some View {
        let lang = langManager.current
        VStack(spacing: 20) {
            if let vg = vm.selectedVersionGroup {
                let moves = vm.movesForVersionGroup(vg)
                if !moves.isEmpty {
                    PokemonMoveSectionView(
                        movesByCategory: moves,
                        vm: vm,
                        language: lang
                    )
                } else {
                    Text(L10n.noMovesForVersion(lang))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 40)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }

    // MARK: - Header
    private func headerSection(detail: PokemonDetail) -> some View {
        let lang = langManager.current
        return ZStack(alignment: .bottom) {
            vm.headerColor
                .ignoresSafeArea(edges: .top)

            Circle()
                .strokeBorder(.white.opacity(0.2), lineWidth: 2)
                .frame(width: 220, height: 220)
                .offset(x: 60, y: 60)

            VStack(spacing: 0) {
                Spacer().frame(height: topBarInset)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: "#%03d", detail.id))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white.opacity(0.8))

                        Text(vm.displayName(language: lang))
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        if let genus = vm.genus(language: lang) {
                            Text(genus)
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.85))
                        }

                        HStack(spacing: 6) {
                            ForEach(detail.typeNames, id: \.self) { t in
                                TypeBadgeView(typeName: t, style: .medium)
                            }
                        }
                        .padding(.top, 4)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)

                ZStack {
                    if let img = artworkImage {
                        Image(uiImage: img)
                            .resizable().scaledToFit()
                            .opacity(showShiny ? 0 : 1)
                    } else {
                        Image(systemName: "questionmark.circle.fill")
                            .resizable().scaledToFit()
                            .foregroundStyle(.white.opacity(0.4))
                            .opacity(showShiny ? 0 : 1)
                    }
                    if let img = shinyArtworkImage {
                        Image(uiImage: img)
                            .resizable().scaledToFit()
                            .opacity(showShiny ? 1 : 0)
                    }
                }
                .frame(width: 180, height: 180)
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                .overlay(alignment: .topTrailing) {
                    if showShiny {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                            .shadow(color: .yellow.opacity(0.6), radius: 4)
                            .padding(6)
                    }
                }
                .scaleEffect(showShiny ? 1.04 : 1.0)
                .animation(.spring(response: 0.35, dampingFraction: 0.6), value: showShiny)
                .onTapGesture {
                    withAnimation { showShiny.toggle() }
                }
            }
        }
    }

    // MARK: - Description
    private func descriptionSection(text: String) -> some View {
        SectionCard(title: L10n.sectionPokedexEntry(langManager.current)) {
            Text(text)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Info
    private func infoSection(detail: PokemonDetail) -> some View {
        let lang = langManager.current
        var names: [String: String] = [:]
        for slot in detail.abilities {
            names[slot.ability.name] = vm.abilityDisplayName(slot.ability.name, language: lang)
        }
        return BasicInfoSection(detail: detail, species: vm.species, abilityDisplayNames: names, language: lang)
    }

    // MARK: - Stats
    private func statsSection(detail: PokemonDetail) -> some View {
        let lang = langManager.current
        let color = vm.headerColor
        let total = detail.stats.reduce(0) { $0 + $1.baseStat }
        return SectionCard(title: L10n.sectionBaseStats(lang)) {
            VStack(spacing: 10) {
                ForEach(detail.stats, id: \.stat.name) { stat in
                    StatBarView(stat: stat, color: color)
                }
                // 合计行与其他行样式一致
                TotalStatRowView(label: L10n.statsTotal(lang), total: total, color: color)
            }
        }
    }

    // MARK: - Evolution
    private func evolutionSection() -> some View {
        let lang = langManager.current
        return SectionCard(title: L10n.sectionEvolution(lang)) {
            VStack(spacing: 12) {
                ForEach(Array(vm.evolutionSteps.enumerated()), id: \.offset) { _, steps in
                    EvolutionChainView(steps: steps,
                                      names: vm.evolutionDisplayNames(for: lang),
                                      conditions: vm.evolutionConditions(for: lang))
                }
            }
        }
    }

    // MARK: - Error
    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text(message)
                .multilineTextAlignment(.center)
            Button(L10n.retry(langManager.current)) { Task { await vm.load(id: pokemonID, language: langManager.current) } }
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Section Card
struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
            content
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Version Picker Sheet
struct VersionPickerSheet: View {
    let availableVersionGroups: Set<String>
    let selectedVersionGroup: String?
    let language: AppLanguage
    let onSelect: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(GameGeneration.allVersionGroupsOrdered.reversed().filter { availableVersionGroups.contains($0) }, id: \.self) { vg in
                    versionRow(vg: vg)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(L10n.selectVersion(language))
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

    @ViewBuilder
    private func versionRow(vg: String) -> some View {
        let isAvailable = availableVersionGroups.contains(vg)
        let isSelected  = selectedVersionGroup == vg

        Button {
            guard isAvailable else { return }
            onSelect(vg)
            dismiss()
        } label: {
            HStack(spacing: 14) {
                Image("vg_\(vg)")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                    .saturation(isAvailable ? 1 : 0)
                    .opacity(isAvailable ? 1 : 0.5)

                Text(GameGeneration.versionGroupDisplayName(vg, language: language))
                    .foregroundStyle(isAvailable ? .primary : .tertiary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.blue)
                        .font(.title3)
                } else {
                    Circle()
                        .strokeBorder(
                            isAvailable ? Color(.separator) : Color(.systemGray5),
                            lineWidth: 1.5
                        )
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.vertical, 4)
        }
        .disabled(!isAvailable)
    }
}
