import SwiftUI

struct StatBarView: View {
    let stat: PokemonStatItem
    let color: Color
    @EnvironmentObject private var langManager: LanguageManager
    @State private var animate = false

    private var label: String {
        StatEnum(rawValue: stat.stat.name)?.name(for: langManager.current) ?? stat.stat.name
    }
    private let maxStat: Double = 255

    var body: some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 44, alignment: .trailing)

            Text("\(stat.baseStat)")
                .font(.caption)
                .fontWeight(.semibold)
                .frame(width: 32, alignment: .trailing)
                .monospacedDigit()

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                    Capsule()
                        .fill(color.gradient)
                        .frame(width: animate
                               ? geo.size.width * CGFloat(stat.baseStat) / maxStat
                               : 0,
                               height: 8)
                        .animation(.spring(duration: 0.8, bounce: 0.1), value: animate)
                }
            }
            .frame(height: 8)
        }
        .onAppear { animate = true }
    }
}

struct TotalStatRowView: View {
    let label: String
    let total: Int
    let color: Color
    @State private var animate = false

    private let maxTotal: Double = 780

    var body: some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 44, alignment: .trailing)

            Text("\(total)")
                .font(.caption)
                .fontWeight(.semibold)
                .frame(width: 32, alignment: .trailing)
                .monospacedDigit()

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                    Capsule()
                        .fill(color.gradient)
                        .frame(width: animate
                               ? geo.size.width * CGFloat(total) / maxTotal
                               : 0,
                               height: 8)
                        .animation(.spring(duration: 0.8, bounce: 0.1), value: animate)
                }
            }
            .frame(height: 8)
        }
        .onAppear { animate = true }
    }
}
