import SwiftUI

struct PokemonEncounterSectionView: View {
    let encounters: [PokemonDetailViewModel.GenEncounterEntry]
    let language: AppLanguage

    var body: some View {
        SectionCard(title: sectionTitle) {
            if encounters.isEmpty {
                Text(emptyText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(spacing: 0) {
                    ForEach(encounters) { enc in
                        encounterRow(enc)
                        Divider()
                    }
                }
            }
        }
    }

    private var sectionTitle: String {
        switch language {
        case .chinese:  return "遭遇地点"
        case .english:  return "Encounters"
        case .japanese: return "出現場所"
        }
    }

    private var emptyText: String {
        switch language {
        case .chinese:  return "无法在野外遭遇"
        case .english:  return "Not available in the wild"
        case .japanese: return "野生では出現しない"
        }
    }

    private func encounterRow(_ enc: PokemonDetailViewModel.GenEncounterEntry) -> some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(enc.locationName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(localizedMethod(enc.method))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                let levelText = enc.maxLevel > enc.minLevel
                    ? "Lv.\(enc.minLevel)-\(enc.maxLevel)"
                    : "Lv.\(enc.minLevel)"
                Text(levelText)
                    .font(.caption)
                    .monospacedDigit()
                Text("\(enc.chance)%")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }

    private func localizedMethod(_ method: String) -> String {
        switch language {
        case .chinese:
            let map: [String: String] = [
                "walk":"草丛/步行", "surf":"冲浪", "old-rod":"旧钓竿",
                "good-rod":"好钓竿", "super-rod":"超级钓竿", "rock-smash":"碎岩",
                "headbutt":"头锤树", "gift":"特定获取", "rock-climb":"攀岩", "fishing":"钓鱼"
            ]
            return map[method] ?? method.replacingOccurrences(of: "-", with: " ").capitalized
        case .japanese:
            let map: [String: String] = [
                "walk":"あるく", "surf":"なみのり", "old-rod":"ぼろいつりざお",
                "good-rod":"いいつりざお", "super-rod":"すごいつりざお",
                "rock-smash":"いわくだき", "headbutt":"ずつき", "gift":"もらう"
            ]
            return map[method] ?? method.replacingOccurrences(of: "-", with: " ").capitalized
        case .english:
            let map: [String: String] = [
                "walk":"Walking", "surf":"Surfing", "old-rod":"Old Rod",
                "good-rod":"Good Rod", "super-rod":"Super Rod",
                "rock-smash":"Rock Smash", "headbutt":"Headbutt", "gift":"Gift"
            ]
            return map[method] ?? method.replacingOccurrences(of: "-", with: " ").capitalized
        }
    }
}
