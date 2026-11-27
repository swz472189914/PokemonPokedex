import SwiftUI

struct ItemListView: View {
    @StateObject private var vm = ItemListViewModel()
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        let lang = langManager.current
        NavigationStack {
            ItemListContent(vm: vm)
                .navigationTitle(L10n.itemsTitle(lang))
                .searchable(text: $vm.searchText, prompt: L10n.searchItems(lang))
        }
        .task { await vm.load(language: lang) }
        .onChange(of: langManager.current) {
            Task { await vm.reloadForLanguage(langManager.current) }
        }
    }
}

// MARK: - Content (embeddable without NavigationStack)
struct ItemListContent: View {
    @ObservedObject var vm: ItemListViewModel
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        let lang = langManager.current
        VStack(spacing: 0) {
            categoryFilterBar
                .padding(.horizontal)
                .padding(.vertical, 6)
            Divider()
            Group {
                if vm.isLoading && vm.items.isEmpty {
                    ProgressView(L10n.loadingItems(lang))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let err = vm.errorMessage {
                    errorView(message: err)
                } else {
                    itemList
                }
            }
        }
    }

    private var categoryFilterBar: some View {
        let lang = langManager.current
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                categoryChip(label: L10n.allCategories(lang), category: nil)
                ForEach(vm.availableCategories, id: \.self) { pocket in
                    categoryChip(
                        label: ItemSummary.pocketDisplayName(pocket, language: lang),
                        category: pocket
                    )
                }
            }
        }
    }

    private func categoryChip(label: String, category: String?) -> some View {
        let isSelected = vm.selectedCategory == category
        return Button {
            vm.selectedCategory = category
        } label: {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }

    private var itemList: some View {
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
            ForEach(vm.filteredItems) { item in
                ItemRowView(item: item)
            }
        }
        .listStyle(.plain)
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
struct ItemRowView: View {
    let item: ItemSummary
    @EnvironmentObject private var langManager: LanguageManager

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let urlStr = item.spriteURL, let url = URL(string: urlStr) {
                    CachedAsyncImage(url: url) { img in
                        img.resizable().scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                } else {
                    Image(systemName: "bag.fill")
                        .resizable().scaledToFit()
                        .foregroundStyle(Color(.systemGray3))
                }
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(item.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    if let cat = item.pocket {
                        Text(ItemSummary.pocketDisplayName(cat, language: langManager.current))
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .clipShape(Capsule())
                    }
                }
                if let desc = item.description {
                    Text(desc)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
