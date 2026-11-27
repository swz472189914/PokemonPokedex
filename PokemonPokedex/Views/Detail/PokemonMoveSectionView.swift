import SwiftUI

struct PokemonMoveSectionView: View {
    let movesByCategory: [MoveLearnMethod: [PokemonDetailViewModel.GenMoveEntry]]
    @ObservedObject var vm: PokemonDetailViewModel
    let language: AppLanguage

    @State private var selectedMethod: MoveLearnMethod = .levelUp
    @State private var selectedMove: MoveSheetItem?

    private struct MoveSheetItem: Identifiable {
        let id = UUID()
        let name: String
    }

    private var availableMethods: [MoveLearnMethod] {
        [.levelUp, .machine, .egg, .tutor, .reminder, .train]
            .filter { movesByCategory[$0]?.isEmpty == false }
    }

    private var currentMoves: [PokemonDetailViewModel.GenMoveEntry] {
        movesByCategory[selectedMethod] ?? []
    }

    var body: some View {
        SectionCard(title: L10n.detailTabMoves(language)) {
            VStack(spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(availableMethods, id: \.self) { method in
                            methodChip(method)
                        }
                    }
                }

                if vm.isLoadingMoves && currentMoves.allSatisfy({ vm.moveDetails[$0.moveName] == nil }) {
                    HStack {
                        ProgressView()
                        Text(L10n.loadingMoves(language))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                } else {
                    Divider()
                    HStack(spacing: 12) {
                        if selectedMethod == .levelUp {
                            Text(L10n.colLevel(language))
                                .font(.caption2).foregroundStyle(.secondary)
                                .frame(width: 28, alignment: .center)
                        }
                        Text(L10n.colType(language))
                            .font(.caption2).foregroundStyle(.secondary)
                            .frame(width: 60, alignment: .center)
                        Text(L10n.colMoveName(language))
                            .font(.caption2).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(L10n.colCategory(language))
                            .font(.caption2).foregroundStyle(.secondary)
                            .frame(width: 20, alignment: .center)
                        Text(L10n.colPowerAcc(language))
                            .font(.caption2).foregroundStyle(.secondary)
                            .frame(width: 36, alignment: .trailing)
                    }

                    ForEach(currentMoves) { entry in
                        Button {
                            selectedMove = MoveSheetItem(name: entry.moveName)
                        } label: {
                            moveRow(entry)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Divider()
                    }
                }
            }
        }
        .onAppear {
            if let first = availableMethods.first, !availableMethods.contains(selectedMethod) {
                selectedMethod = first
            }
        }
        .onChange(of: availableMethods) {
            if !availableMethods.contains(selectedMethod) {
                selectedMethod = availableMethods.first ?? .levelUp
            }
        }
        .sheet(item: $selectedMove) { item in
            MoveLearnerSheetView(
                moveName: item.name,
                moveDetail: vm.moveDetails[item.name],
                versionGroup: vm.selectedVersionGroup,
                language: language
            )
        }
    }

    private func methodChip(_ method: MoveLearnMethod) -> some View {
        let isSelected = method == selectedMethod
        return Button { selectedMethod = method } label: {
            Text(method.displayName(for: language))
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }

    private func moveRow(_ entry: PokemonDetailViewModel.GenMoveEntry) -> some View {
        let moveDetail  = vm.moveDetails[entry.moveName]
        let name        = vm.localizedMoveName(entry.moveName, language: language)
        let typeEnum    = moveDetail.flatMap { PokemonTypeEnum(rawValue: $0.type.name) }
        let damageClass = moveDetail?.damageClass.name

        return HStack(spacing: 12) {
            if selectedMethod == .levelUp {
                Text(entry.level == 0 ? "—" : "\(entry.level)")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 28, alignment: .center)
            }

            if let te = typeEnum {
                Text(te.name(for: language))
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(te.color)
                    .clipShape(Capsule())
                    .frame(width: 60, alignment: .center)
            } else {
                Color.clear.frame(width: 60, height: 24)
            }

            Text(name)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: categoryIconName(damageClass))
                .foregroundStyle(categoryIconColor(damageClass))
                .frame(width: 20)

            VStack(alignment: .trailing, spacing: 1) {
                Text(moveDetail?.power.map { "\($0)" } ?? "—")
                    .font(.caption2)
                    .monospacedDigit()
                Text(moveDetail?.accuracy.map { "\($0)%" } ?? "—")
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .frame(width: 36)
        }
        .padding(.vertical, 4)
    }

    private func categoryIconName(_ damageClass: String?) -> String {
        switch damageClass {
        case "physical": return "burst.fill"
        case "special":  return "sparkles"
        default:         return "minus.circle"
        }
    }

    private func categoryIconColor(_ damageClass: String?) -> Color {
        switch damageClass {
        case "physical": return Color(hex: "#C03028")
        case "special":  return Color(hex: "#6890F0")
        default:         return Color(hex: "#A8A878")
        }
    }
}
