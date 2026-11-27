import SwiftUI

struct MoveLearnerSheetView: View {
    let moveName: String
    let moveDetail: MoveDetail?
    let versionGroup: String?
    let language: AppLanguage

    @StateObject private var vm = MoveLearnerViewModel()
    @EnvironmentObject private var langManager: LanguageManager
    @Environment(\.dismiss) private var dismiss

    private var localizedName: String {
        let detail = moveDetail ?? vm.fetchedMoveDetail
        return detail?.localizedName(for: language)
            ?? moveName.split(separator: "-").map { $0.capitalized }.joined(separator: " ")
    }

    private var effectiveDetail: MoveDetail? {
        moveDetail ?? vm.fetchedMoveDetail
    }

    var body: some View {
        NavigationStack {
            List {
                if let detail = effectiveDetail {
                    Section {
                        moveInfoRow(detail: detail)
                    }
                    if let desc = detail.localizedDescription(for: language) {
                        Section {
                            Text(desc)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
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
                } else if vm.groups.isEmpty {
                    Section {
                        Text(versionGroup != nil ? L10n.noLearnDataForVersion(language) : L10n.noLearnData(language))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .listRowSeparator(.hidden)
                    }
                }

                ForEach(vm.groups, id: \.method) { group in
                    let isExpanded = vm.expandedMethods.contains(group.method)
                    Section {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                if isExpanded {
                                    vm.expandedMethods.remove(group.method)
                                } else {
                                    vm.expandedMethods.insert(group.method)
                                }
                            }
                        } label: {
                            HStack {
                                Text(group.method.displayName(for: language))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("\(group.entries.count)")
                                    .font(.caption)
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .rotationEffect(.degrees(isExpanded ? 90 : 0))
                            }
                        }
                        .buttonStyle(.plain)

                        if isExpanded {
                            ForEach(group.entries) { entry in
                                NavigationLink(value: entry.id) {
                                    learnerRow(entry: entry, showLevel: group.method == .levelUp)
                                }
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
        .task(id: moveName) {
            await vm.load(moveName: moveName, versionGroup: versionGroup, language: language)
        }
    }

    // MARK: - Move Info Row

    private func moveInfoRow(detail: MoveDetail) -> some View {
        HStack(spacing: 16) {
            if let typeEnum = detail.typeEnum {
                Text(typeEnum.name(for: language))
                    .font(.caption2).fontWeight(.semibold).foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(typeEnum.color)
                    .clipShape(Capsule())
            }

            Image(systemName: categoryIconName(detail.damageClass.name))
                .foregroundStyle(categoryIconColor(detail.damageClass.name))

            Spacer()

            statCell(label: L10n.statPower(language),    value: detail.power.map { "\($0)" } ?? "—")
            statCell(label: L10n.statAccuracy(language), value: detail.accuracy.map { "\($0)%" } ?? "—")
            statCell(label: "PP",                        value: detail.pp.map { "\($0)" } ?? "—")
        }
    }

    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 1) {
            Text(label).font(.caption2).foregroundStyle(.secondary)
            Text(value).font(.caption).fontWeight(.semibold).monospacedDigit()
        }
    }

    // MARK: - Learner Row

    private func learnerRow(entry: MoveLearnerViewModel.Entry, showLevel: Bool) -> some View {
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

            if showLevel && entry.level > 0 {
                Text("Lv.\(entry.level)")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    // MARK: - Category Helpers

    private func categoryIconName(_ damageClass: String) -> String {
        switch damageClass {
        case "physical": return "burst.fill"
        case "special":  return "sparkles"
        default:         return "minus.circle"
        }
    }

    private func categoryIconColor(_ damageClass: String) -> Color {
        switch damageClass {
        case "physical": return Color(hex: "#C03028")
        case "special":  return Color(hex: "#6890F0")
        default:         return Color(hex: "#A8A878")
        }
    }
}
