import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case chinese  = "zh-hans"
    case english  = "en"
    case japanese = "ja-Hrkt"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chinese:  return "中文"
        case .english:  return "English"
        case .japanese: return "日本語"
        }
    }

    var flagEmoji: String {
        switch self {
        case .chinese:  return "🇨🇳"
        case .english:  return "🇬🇧"
        case .japanese: return "🇯🇵"
        }
    }

    // Ordered list of PokeAPI language codes to try for this language
    var apiCodes: [String] {
        switch self {
        case .chinese:  return ["zh-hans", "zh-hant"]
        case .english:  return ["en"]
        case .japanese: return ["ja-hrkt", "ja"]
        }
    }
}

class LanguageManager: ObservableObject {
    @AppStorage("appLanguage") var languageCode: String = AppLanguage.chinese.rawValue {
        didSet { objectWillChange.send() }
    }

    var current: AppLanguage {
        get { AppLanguage(rawValue: languageCode) ?? .chinese }
        set { languageCode = newValue.rawValue }
    }
}
