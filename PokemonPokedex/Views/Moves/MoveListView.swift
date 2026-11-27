import SwiftUI

struct MoveListView: View {
    @StateObject private var vm = MoveListViewModel()
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        let lang = langManager.current
        NavigationStack {
            MoveListContent(vm: vm)
                .navigationTitle(L10n.movesTitle(lang))
                .searchable(text: $vm.searchText, prompt: L10n.searchMoves(lang))
        }
        .task { await vm.load(language: lang) }
    }
}

// MARK: - Content (embeddable without NavigationStack)
struct MoveListContent: View {
    @ObservedObject var vm: MoveListViewModel
    @EnvironmentObject private var langManager: LanguageManager
    @State private var selectedMove: MoveSheetItem?

    struct MoveSheetItem: Identifiable {
        let id = UUID()
        let name: String
        let detail: MoveDetail?
    }

    var body: some View {
        let lang = langManager.current
        VStack(spacing: 0) {
            typeFilterBar
                .padding(.horizontal)
                .padding(.vertical, 6)
            Divider()
            categoryFilterBar
                .padding(.horizontal)
                .padding(.vertical, 6)
            Divider()
            Group {
                if vm.isLoading && vm.moves.isEmpty {
                    ProgressView(L10n.loadingMoves(lang))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let err = vm.errorMessage {
                    errorView(message: err)
                } else {
                    moveList
                }
            }
        }
        .sheet(item: $selectedMove) { item in
            MoveLearnerSheetView(
                moveName: item.name,
                moveDetail: item.detail,
                versionGroup: nil,
                language: lang
            )
            .environmentObject(langManager)
        }
    }

    private var categoryFilterBar: some View {
        let lang = langManager.current
        return HStack(spacing: 6) {
            categoryChip(label: L10n.categoryAll(lang),      category: nil,        icon: nil,              color: .accentColor)
            categoryChip(label: L10n.categoryPhysical(lang), category: "physical", icon: "burst.fill",     color: Color(hex: "#C03028"))
            categoryChip(label: L10n.categorySpecial(lang),  category: "special",  icon: "sparkles",       color: Color(hex: "#6890F0"))
            categoryChip(label: L10n.categoryStatus(lang),   category: "status",   icon: "minus.circle",   color: Color(hex: "#A8A878"))
            Spacer()
        }
    }

    private func categoryChip(label: String, category: String?, icon: String?, color: Color) -> some View {
        let isSelected = vm.selectedCategory == category
        return Button {
            vm.selectedCategory = category
        } label: {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(label)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(isSelected ? color : Color(.systemGray5))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }

    private var typeFilterBar: some View {
        let lang = langManager.current
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                typeChip(label: L10n.allTypes(lang), typeName: nil)
                ForEach(PokemonTypeEnum.allCases, id: \.self) { t in
                    typeChip(label: t.name(for: lang), typeName: t.rawValue)
                }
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

    private var moveList: some View {
        let lang = langManager.current
        return ScrollViewReader { proxy in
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
                    .id("top")
                    .listRowSeparator(.hidden)
                } else {
                    Color.clear.frame(height: 0).id("top")
                }
                ForEach(vm.filteredMoves) { move in
                    Button {
                        selectedMove = MoveSheetItem(
                            name: move.name,
                            detail: vm.moveDetails[move.id]
                        )
                    } label: {
                        MoveRowView(move: move, language: lang)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .listStyle(.plain)
            .onChange(of: vm.selectedType)     { proxy.scrollTo("top", anchor: .top) }
            .onChange(of: vm.selectedCategory) { proxy.scrollTo("top", anchor: .top) }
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

// MARK: - Row
struct MoveRowView: View {
    let move: MoveSummary
    let language: AppLanguage

    private var categoryIcon: String {
        switch move.category {
        case "physical": return "burst.fill"
        case "special":  return "sparkles"
        default:         return "minus.circle"
        }
    }

    private var categoryColor: Color {
        switch move.category {
        case "physical": return Color(hex: "#C03028")
        case "special":  return Color(hex: "#6890F0")
        default:         return Color(hex: "#A8A878")
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            if let typeEnum = move.typeEnum {
                Text(typeEnum.name(for: language))
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(typeEnum.color)
                    .clipShape(Capsule())
                    .frame(width: 60, alignment: .center)
            } else {
                Color.clear.frame(width: 60, height: 24)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(move.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if let desc = move.description {
                    Text(desc)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: categoryIcon)
                .foregroundStyle(categoryColor)
                .frame(width: 20)
            VStack(alignment: .trailing, spacing: 1) {
                Text(move.power.map { "\($0)" } ?? "—")
                    .font(.caption2)
                    .monospacedDigit()
                Text(move.accuracy.map { "\($0)%" } ?? "—")
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .frame(width: 36)
        }
        .padding(.vertical, 4)
    }
}
