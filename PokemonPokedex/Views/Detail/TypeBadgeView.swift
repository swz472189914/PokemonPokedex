import SwiftUI

struct TypeBadgeView: View {
    let typeName: String
    var style: TypeBadgeStyle = .medium
    @EnvironmentObject private var langManager: LanguageManager

    private var typeEnum: PokemonTypeEnum? { PokemonTypeEnum(rawValue: typeName) }
    private var label: String { typeEnum?.name(for: langManager.current) ?? typeName }
    private var color: Color { typeEnum?.color ?? Color(.systemGray) }

    var body: some View {
        Text(label)
            .font(style == .small ? .caption2 : .caption)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .padding(.horizontal, style == .small ? 8 : 12)
            .padding(.vertical, style == .small ? 3 : 5)
            .background(color.opacity(style == .small ? 0.75 : 1))
            .clipShape(Capsule())
    }
}

enum TypeBadgeStyle { case small, medium }
