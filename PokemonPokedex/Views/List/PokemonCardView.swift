import SwiftUI

struct PokemonCardView: View {
    let summary: PokemonSummary
    @EnvironmentObject private var langManager: LanguageManager

    private var numberText: String {
        if let regional = summary.regionalNumber {
            return String(format: "#%03d", regional)
        }
        return summary.numberText
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 16)
                .fill(summary.cardBackground.gradient)

            Image(systemName: "circle.dotted")
                .font(.system(size: 90))
                .foregroundStyle(.white.opacity(0.15))
                .offset(x: 30, y: 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(numberText)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white.opacity(0.8))

                Text(summary.displayName(for: langManager.current))
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    ForEach(summary.types, id: \.self) { typeName in
                        TypeBadgeView(typeName: typeName, style: .small)
                    }
                }
            }
            .padding(12)

            Group {
                if let url = summary.artworkURL ?? summary.spriteURL,
                   let imageURL = URL(string: url) {
                    CachedAsyncImage(url: imageURL) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        placeholderImage.overlay(ProgressView().scaleEffect(0.6))
                    }
                } else {
                    placeholderImage
                }
            }
            .frame(width: 90, height: 90)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(.trailing, 8)
            .padding(.top, 8)
        }
        .frame(height: 120)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var placeholderImage: some View {
        Image(systemName: "questionmark.circle.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.white.opacity(0.4))
    }
}
