import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var langManager: LanguageManager
    @AppStorage("appearanceMode") private var appearanceMode: Int = 0
    @AppStorage("themeType") private var themeType: String = ""
    @AppStorage("localCacheEnabled") private var localCacheEnabled: Bool = false
    @StateObject private var downloadVM = DownloadViewModel()
    @State private var showClearConfirm = false

    var body: some View {
        let lang = langManager.current
        NavigationStack {
            List {
                Section(L10n.settingsAppearance(lang)) {
                    Picker(selection: $appearanceMode) {
                        Label(L10n.settingsSystemTheme(lang), systemImage: "circle.lefthalf.filled").tag(0)
                        Label(L10n.settingsLightTheme(lang),  systemImage: "sun.max").tag(1)
                        Label(L10n.settingsDarkTheme(lang),   systemImage: "moon").tag(2)
                    } label: {
                        Label(L10n.settingsTheme(lang), systemImage: "paintbrush")
                    }
                    .pickerStyle(.menu)

                    Picker(selection: Binding(
                        get: { langManager.current },
                        set: { langManager.current = $0 }
                    )) {
                        ForEach(AppLanguage.allCases) { l in
                            Text(l.flagEmoji + " " + l.displayName).tag(l)
                        }
                    } label: {
                        Label(L10n.settingsLanguage(lang), systemImage: "globe")
                    }
                    .pickerStyle(.menu)

                    themeColorRow(lang: lang)
                }

                localDataSection(lang: lang)

                Section(L10n.settingsAbout(lang)) {
                    LabeledContent(L10n.settingsDataSource(lang), value: "PokéAPI (pokeapi.co)")
                    LabeledContent(L10n.settingsVersion(lang),    value: "1.0")
                }
            }
            .navigationTitle(L10n.settingsTitle(lang))
        }
        .onAppear { downloadVM.refreshStorageSize() }
    }

    @ViewBuilder
    private func themeColorRow(lang: AppLanguage) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(L10n.settingsThemeColor(lang), systemImage: "paintpalette")
                .font(.body)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 9), spacing: 8) {
                // No theme option
                Button { themeType = "" } label: {
                    ZStack {
                        Circle().fill(Color(.systemGray5))
                        Image(systemName: "circle.slash")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                        if themeType == "" {
                            Circle().strokeBorder(Color(.systemGray2), lineWidth: 2.5)
                        }
                    }
                    .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)

                // Individual type colors
                ForEach(PokemonTypeEnum.allCases, id: \.self) { type in
                    Button { themeType = type.rawValue } label: {
                        ZStack {
                            Circle().fill(type.color)
                            if themeType == type.rawValue {
                                Circle().strokeBorder(.white, lineWidth: 2.5)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func localDataSection(lang: AppLanguage) -> some View {
        Section {
            Toggle(isOn: $localCacheEnabled) {
                Label(L10n.settingsLocalDataToggle(lang), systemImage: "internaldrive")
            }

            Text(L10n.settingsLocalDataDesc(lang))
                .font(.caption)
                .foregroundStyle(.secondary)

            if localCacheEnabled {
                switch downloadVM.downloadState {
                case .idle:
                    Button {
                        downloadVM.startDownload()
                    } label: {
                        Label(L10n.settingsLocalDataDownload(lang), systemImage: "arrow.down.circle")
                    }

                case .downloading(let current, let total):
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.settingsLocalDataDownloading(lang, current: current, total: total))
                            .font(.subheadline)
                        ProgressView(value: downloadVM.progress)
                    }
                    .padding(.vertical, 2)

                    Button(role: .destructive) {
                        downloadVM.cancelDownload()
                    } label: {
                        Label(L10n.settingsLocalDataCancel(lang), systemImage: "xmark.circle")
                    }

                case .done:
                    Label(L10n.settingsLocalDataDone(lang), systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)

                case .failed(let msg):
                    VStack(alignment: .leading, spacing: 4) {
                        Label(msg, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                        Button {
                            downloadVM.startDownload()
                        } label: {
                            Text(L10n.retry(lang))
                        }
                    }
                }

                if !downloadVM.storageSize.isEmpty {
                    LabeledContent(L10n.settingsLocalDataStorage(lang), value: downloadVM.storageSize)
                }

                Button(role: .destructive) {
                    showClearConfirm = true
                } label: {
                    Label(L10n.settingsLocalDataClear(lang), systemImage: "trash")
                }
                .confirmationDialog(L10n.settingsLocalDataClear(lang),
                                    isPresented: $showClearConfirm,
                                    titleVisibility: .visible) {
                    Button(L10n.settingsLocalDataClear(lang), role: .destructive) {
                        downloadVM.clearLocalData()
                    }
                }
            }
        } header: {
            Text(L10n.settingsLocalData(lang))
        }
    }
}
