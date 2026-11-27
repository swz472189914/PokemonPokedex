import SwiftUI

struct EvolutionChainView: View {
    let steps: [Int]
    let names: [Int: String]
    let conditions: [Int: String]
    @State private var artworkURLs: [Int: String] = [:]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(Array(steps.enumerated()), id: \.offset) { idx, speciesID in
                    if idx > 0 {
                        VStack(spacing: 2) {
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let cond = conditions[speciesID] {
                                Text(cond)
                                    .font(.system(size: 9))
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(3)
                                    .frame(maxWidth: 54)
                            }
                        }
                        .frame(minWidth: 54)
                    }
                    NavigationLink(value: speciesID) {
                        evoNode(id: speciesID)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
        .task { await loadArtwork() }
    }

    private func evoNode(id: Int) -> some View {
        VStack(spacing: 4) {
            Group {
                if let urlStr = artworkURLs[id], let url = URL(string: urlStr) {
                    CachedAsyncImage(url: url) { img in
                        img.resizable().scaledToFit()
                    } placeholder: {
                        placeholder
                    }
                } else {
                    placeholder
                }
            }
            .frame(width: 70, height: 70)

            Text(names[id] ?? "#\(id)")
                .font(.caption2)
                .fontWeight(.medium)
                .lineLimit(1)

            Text(String(format: "#%03d", id))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 80)
    }

    private var placeholder: some View {
        Image(systemName: "questionmark.circle")
            .resizable()
            .scaledToFit()
            .foregroundStyle(Color(.systemGray4))
    }

    private func loadArtwork() async {
        await withTaskGroup(of: (Int, String?).self) { group in
            for id in steps {
                group.addTask {
                    let d = try? await PokeAPIService.shared.fetchPokemon(id: id)
                    return (id, d?.artworkURL ?? d?.sprites.frontDefault)
                }
            }
            for await (id, url) in group {
                if let url { artworkURLs[id] = url }
            }
        }
    }
}
