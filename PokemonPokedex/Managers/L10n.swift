import Foundation

enum L10n {
    private static func s(_ lang: AppLanguage, zh: String, en: String, ja: String) -> String {
        switch lang {
        case .chinese:  return zh
        case .english:  return en
        case .japanese: return ja
        }
    }

    // MARK: - Tab bar
    static func tabPokedex(_ lang: AppLanguage)   -> String { s(lang, zh: "图鉴",  en: "Pokédex",   ja: "図鑑") }
    static func tabReference(_ lang: AppLanguage) -> String { s(lang, zh: "资料",  en: "Reference",  ja: "資料") }
    static func tabSettings(_ lang: AppLanguage)  -> String { s(lang, zh: "设置",  en: "Settings",   ja: "設定") }

    // MARK: - Settings
    static func settingsTitle(_ lang: AppLanguage)       -> String { s(lang, zh: "设置",    en: "Settings",    ja: "設定") }
    static func settingsAppearance(_ lang: AppLanguage)  -> String { s(lang, zh: "外观",    en: "Appearance",  ja: "外観") }
    static func settingsTheme(_ lang: AppLanguage)       -> String { s(lang, zh: "主题",    en: "Theme",       ja: "テーマ") }
    static func settingsSystemTheme(_ lang: AppLanguage) -> String { s(lang, zh: "跟随系统", en: "System",     ja: "システム") }
    static func settingsLightTheme(_ lang: AppLanguage)  -> String { s(lang, zh: "浅色",    en: "Light",       ja: "ライト") }
    static func settingsDarkTheme(_ lang: AppLanguage)   -> String { s(lang, zh: "深色",    en: "Dark",        ja: "ダーク") }
    static func settingsLanguage(_ lang: AppLanguage)    -> String { s(lang, zh: "语言",    en: "Language",    ja: "言語") }
    static func settingsThemeColor(_ lang: AppLanguage)  -> String { s(lang, zh: "主题色",  en: "Accent Color", ja: "テーマカラー") }
    static func settingsAbout(_ lang: AppLanguage)       -> String { s(lang, zh: "关于",    en: "About",       ja: "について") }
    static func settingsDataSource(_ lang: AppLanguage)  -> String { s(lang, zh: "数据来源", en: "Data Source", ja: "データソース") }
    static func settingsVersion(_ lang: AppLanguage)     -> String { s(lang, zh: "版本",    en: "Version",     ja: "バージョン") }

    // MARK: - Reference
    static func referenceTitle(_ lang: AppLanguage)   -> String { s(lang, zh: "资料",   en: "Reference",    ja: "資料") }
    static func tabMoves(_ lang: AppLanguage)         -> String { s(lang, zh: "招式",   en: "Moves",        ja: "わざ") }
    static func tabAbilities(_ lang: AppLanguage)     -> String { s(lang, zh: "特性",   en: "Abilities",    ja: "特性") }
    static func tabItems(_ lang: AppLanguage)         -> String { s(lang, zh: "道具",   en: "Items",        ja: "どうぐ") }
    static func searchMoves(_ lang: AppLanguage)      -> String { s(lang, zh: "搜索招式", en: "Search moves",     ja: "わざを検索") }
    static func searchAbilities(_ lang: AppLanguage)  -> String { s(lang, zh: "搜索特性", en: "Search abilities", ja: "特性を検索") }
    static func searchItems(_ lang: AppLanguage)      -> String { s(lang, zh: "搜索道具", en: "Search items",     ja: "どうぐを検索") }

    // MARK: - Pokédex list
    static func searchPokemon(_ lang: AppLanguage)    -> String { s(lang, zh: "搜索名称或编号", en: "Search name or number", ja: "名前や番号で検索") }
    static func noPokemonFound(_ lang: AppLanguage)   -> String { s(lang, zh: "没有找到相关宝可梦", en: "No Pokémon found", ja: "ポケモンが見つかりません") }
    static func allTypes(_ lang: AppLanguage)         -> String { s(lang, zh: "全部属性", en: "All Types", ja: "全タイプ") }
    static func selectPokedex(_ lang: AppLanguage)    -> String { s(lang, zh: "选择图鉴", en: "Select Pokédex", ja: "図鑑選択") }
    static func layoutCards(_ lang: AppLanguage)      -> String { s(lang, zh: "卡片", en: "Cards", ja: "カード") }
    static func layoutList(_ lang: AppLanguage)       -> String { s(lang, zh: "列表", en: "List",  ja: "リスト") }
    static func layoutQuick(_ lang: AppLanguage)      -> String { s(lang, zh: "速览", en: "Quick", ja: "クイック") }
    static func pokedexTitle(_ lang: AppLanguage, region: String) -> String {
        s(lang, zh: "\(region)图鉴", en: "\(region) Pokédex", ja: "\(region)図鑑")
    }
    static func loadingPokedex(_ lang: AppLanguage, region: String) -> String {
        s(lang, zh: "正在加载 \(region)图鉴…", en: "Loading \(region) Pokédex…", ja: "\(region)図鑑を読み込み中…")
    }

    // MARK: - Abilities
    static func abilitiesTitle(_ lang: AppLanguage)   -> String { s(lang, zh: "特性列表", en: "Abilities", ja: "特性一覧") }
    static func loadingAbilities(_ lang: AppLanguage) -> String { s(lang, zh: "加载特性…", en: "Loading abilities…", ja: "特性を読み込み中…") }
    static func normalAbility(_ lang: AppLanguage)    -> String { s(lang, zh: "普通特性", en: "Normal", ja: "通常特性") }
    static func hiddenAbility(_ lang: AppLanguage)    -> String { s(lang, zh: "隐藏特性", en: "Hidden", ja: "隠れ特性") }

    // MARK: - Moves
    static func movesTitle(_ lang: AppLanguage)        -> String { s(lang, zh: "招式列表", en: "Moves", ja: "わざ一覧") }
    static func loadingMoves(_ lang: AppLanguage)      -> String { s(lang, zh: "加载招式…", en: "Loading moves…", ja: "わざを読み込み中…") }
    static func categoryAll(_ lang: AppLanguage)       -> String { s(lang, zh: "全部", en: "All",      ja: "すべて") }
    static func categoryPhysical(_ lang: AppLanguage)  -> String { s(lang, zh: "物理", en: "Physical", ja: "物理") }
    static func categorySpecial(_ lang: AppLanguage)   -> String { s(lang, zh: "特殊", en: "Special",  ja: "特殊") }
    static func categoryStatus(_ lang: AppLanguage)    -> String { s(lang, zh: "变化", en: "Status",   ja: "変化") }
    static func statPower(_ lang: AppLanguage)         -> String { s(lang, zh: "威力", en: "Pwr", ja: "威力") }
    static func statAccuracy(_ lang: AppLanguage)      -> String { s(lang, zh: "命中", en: "Acc", ja: "命中") }

    // MARK: - Items
    static func itemsTitle(_ lang: AppLanguage)       -> String { s(lang, zh: "道具列表", en: "Items", ja: "どうぐ一覧") }
    static func loadingItems(_ lang: AppLanguage)     -> String { s(lang, zh: "加载道具…", en: "Loading items…", ja: "どうぐを読み込み中…") }
    static func allCategories(_ lang: AppLanguage)    -> String { s(lang, zh: "全部", en: "All", ja: "すべて") }

    // MARK: - Pokémon detail
    static func loading(_ lang: AppLanguage)              -> String { s(lang, zh: "加载中…",  en: "Loading…",  ja: "読み込み中…") }
    static func detailTabInfo(_ lang: AppLanguage)        -> String { s(lang, zh: "基本",    en: "Info",      ja: "基本") }
    static func detailTabMoves(_ lang: AppLanguage)       -> String { s(lang, zh: "招式",    en: "Moves",     ja: "わざ") }
    static func detailTabEncounters(_ lang: AppLanguage)  -> String { s(lang, zh: "遭遇",    en: "Encounters", ja: "出現") }
    static func sectionBasicInfo(_ lang: AppLanguage)     -> String { s(lang, zh: "基本信息", en: "Basic Info",     ja: "基本情報") }
    static func sectionPokedexEntry(_ lang: AppLanguage)  -> String { s(lang, zh: "图鉴说明", en: "Pokédex Entry",  ja: "図鑑説明") }
    static func sectionBaseStats(_ lang: AppLanguage)     -> String { s(lang, zh: "种族值",  en: "Base Stats",     ja: "種族値") }
    static func sectionEvolution(_ lang: AppLanguage)     -> String { s(lang, zh: "进化链",  en: "Evolution",      ja: "進化") }
    static func statHeight(_ lang: AppLanguage)           -> String { s(lang, zh: "身高",    en: "Height",         ja: "高さ") }
    static func statWeight(_ lang: AppLanguage)           -> String { s(lang, zh: "体重",    en: "Weight",         ja: "重さ") }
    static func statBaseExp(_ lang: AppLanguage)          -> String { s(lang, zh: "基础经验", en: "Base Exp",       ja: "基礎経験値") }
    static func abilityLabel(_ lang: AppLanguage)         -> String { s(lang, zh: "特性",    en: "Ability",        ja: "特性") }
    static func hiddenAbilityLabel(_ lang: AppLanguage)   -> String { s(lang, zh: "隐藏特性", en: "Hidden Ability", ja: "隠れ特性") }
    static func statsTotal(_ lang: AppLanguage)           -> String { s(lang, zh: "合计",    en: "Total",          ja: "合計") }
    static func noMovesForVersion(_ lang: AppLanguage)    -> String { s(lang, zh: "该版本暂无招式数据", en: "No move data for this version", ja: "このバージョンのわざデータはありません") }
    static func noEncountersForVersion(_ lang: AppLanguage) -> String { s(lang, zh: "该版本暂无遭遇地点", en: "No encounter data for this version", ja: "このバージョンの出現データはありません") }
    static func selectVersion(_ lang: AppLanguage)        -> String { s(lang, zh: "选择版本", en: "Select Version", ja: "バージョン選択") }

    // MARK: - Move section columns
    static func colLevel(_ lang: AppLanguage)    -> String { s(lang, zh: "等级",     en: "Lv",      ja: "レベル") }
    static func colType(_ lang: AppLanguage)     -> String { s(lang, zh: "属性",     en: "Type",    ja: "タイプ") }
    static func colMoveName(_ lang: AppLanguage) -> String { s(lang, zh: "招式名称",  en: "Move",    ja: "わざ名") }
    static func colCategory(_ lang: AppLanguage) -> String { s(lang, zh: "分类",     en: "Cat",     ja: "分類") }
    static func colPowerAcc(_ lang: AppLanguage) -> String { s(lang, zh: "威力/命中", en: "Pwr/Acc", ja: "威力/命中") }

    // MARK: - Move learner
    static func loadingProgress(_ lang: AppLanguage, loaded: Int, total: Int) -> String {
        s(lang, zh: "加载中 \(loaded)/\(total)", en: "Loading \(loaded)/\(total)", ja: "読み込み中 \(loaded)/\(total)")
    }
    static func noLearnDataForVersion(_ lang: AppLanguage) -> String {
        s(lang, zh: "该版本暂无学习数据", en: "No learn data for this version", ja: "このバージョンの習得データはありません")
    }
    static func noLearnData(_ lang: AppLanguage) -> String {
        s(lang, zh: "暂无学习数据", en: "No learn data", ja: "習得データなし")
    }

    // MARK: - Species extra info
    static func statCaptureRate(_ lang: AppLanguage)  -> String { s(lang, zh: "捕获率",   en: "Catch Rate",   ja: "捕獲率") }
    static func statEggGroups(_ lang: AppLanguage)    -> String { s(lang, zh: "蛋群",     en: "Egg Groups",   ja: "タマゴグループ") }
    static func statHatchSteps(_ lang: AppLanguage)   -> String { s(lang, zh: "孵化周期",  en: "Hatch Steps",  ja: "孵化歩数") }
    static func statGenderRatio(_ lang: AppLanguage)  -> String { s(lang, zh: "性别比例",  en: "Gender Ratio", ja: "性別比率") }
    static func statEVYield(_ lang: AppLanguage)      -> String { s(lang, zh: "获得努力值", en: "EV Yield",     ja: "獲得努力値") }
    static func genderless(_ lang: AppLanguage)       -> String { s(lang, zh: "无性别",   en: "Genderless",   ja: "性別なし") }
    static func stepsUnit(_ lang: AppLanguage)        -> String { s(lang, zh: "步",       en: "steps",        ja: "歩") }

    static func eggGroupName(_ name: String, _ lang: AppLanguage) -> String {
        switch name {
        case "monster":    return s(lang, zh: "怪兽",   en: "Monster",    ja: "怪獣")
        case "water1":     return s(lang, zh: "水中1",  en: "Water 1",    ja: "水中①")
        case "water2":     return s(lang, zh: "水中2",  en: "Water 2",    ja: "水中②")
        case "water3":     return s(lang, zh: "水中3",  en: "Water 3",    ja: "水中③")
        case "bug":        return s(lang, zh: "虫",     en: "Bug",        ja: "虫")
        case "flying":     return s(lang, zh: "飞行",   en: "Flying",     ja: "飛行")
        case "field":      return s(lang, zh: "陆上",   en: "Field",      ja: "陸上")
        case "fairy":      return s(lang, zh: "妖精",   en: "Fairy",      ja: "妖精")
        case "grass", "plant": return s(lang, zh: "植物", en: "Grass",      ja: "植物")
        case "human-like": return s(lang, zh: "人型",   en: "Human-Like", ja: "人型")
        case "mineral":    return s(lang, zh: "矿物",   en: "Mineral",    ja: "鉱物")
        case "amorphous":  return s(lang, zh: "不定形", en: "Amorphous",  ja: "不定形")
        case "ditto":      return s(lang, zh: "百变怪", en: "Ditto",      ja: "メタモン")
        case "dragon":     return s(lang, zh: "龙",     en: "Dragon",     ja: "ドラゴン")
        case "no-eggs":    return s(lang, zh: "未发现", en: "Undiscovered", ja: "未発見")
        default:           return name.capitalized
        }
    }

    static func evStatName(_ stat: String, _ lang: AppLanguage) -> String {
        switch stat {
        case "hp":              return "HP"
        case "attack":          return s(lang, zh: "攻击", en: "Atk",  ja: "攻撃")
        case "defense":         return s(lang, zh: "防御", en: "Def",  ja: "防御")
        case "special-attack":  return s(lang, zh: "特攻", en: "SpA",  ja: "特攻")
        case "special-defense": return s(lang, zh: "特防", en: "SpD",  ja: "特防")
        case "speed":           return s(lang, zh: "速度", en: "Spe",  ja: "素早さ")
        default:                return stat
        }
    }

    // MARK: - Local Data (Settings)
    static func settingsLocalData(_ lang: AppLanguage)     -> String { s(lang, zh: "本地数据",     en: "Local Data",         ja: "ローカルデータ") }
    static func settingsLocalDataToggle(_ lang: AppLanguage) -> String { s(lang, zh: "保存浏览数据", en: "Save Browsed Data",  ja: "閲覧データを保存") }
    static func settingsLocalDataDesc(_ lang: AppLanguage) -> String {
        s(lang,
          zh: "开启后，浏览过的数据将保存至本地，可供离线使用",
          en: "When enabled, browsed data is saved locally for offline use",
          ja: "オンにすると、閲覧したデータがローカルに保存されオフラインで利用できます")
    }
    static func settingsLocalDataDownload(_ lang: AppLanguage) -> String { s(lang, zh: "下载全部数据",   en: "Download All Data",      ja: "全データをダウンロード") }
    static func settingsLocalDataCancel(_ lang: AppLanguage)   -> String { s(lang, zh: "取消下载",       en: "Cancel Download",        ja: "ダウンロードをキャンセル") }
    static func settingsLocalDataDone(_ lang: AppLanguage)     -> String { s(lang, zh: "下载完成",       en: "Download Complete",      ja: "ダウンロード完了") }
    static func settingsLocalDataStorage(_ lang: AppLanguage)  -> String { s(lang, zh: "本地存储占用",   en: "Local Storage",          ja: "ローカルストレージ") }
    static func settingsLocalDataClear(_ lang: AppLanguage)    -> String { s(lang, zh: "清除本地数据",   en: "Clear Local Data",       ja: "ローカルデータを消去") }
    static func settingsLocalDataDownloading(_ lang: AppLanguage, current: Int, total: Int) -> String {
        s(lang,
          zh: "正在下载 \(current) / \(total)…",
          en: "Downloading \(current) / \(total)…",
          ja: "ダウンロード中 \(current) / \(total)…")
    }

    // MARK: - General
    static func retry(_ lang: AppLanguage)  -> String { s(lang, zh: "重试",   en: "Retry",   ja: "再試行") }
    static func noData(_ lang: AppLanguage) -> String { s(lang, zh: "暂无数据", en: "No data", ja: "データなし") }
}
