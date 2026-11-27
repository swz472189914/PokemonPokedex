import Foundation

final class LocalDataStore {
    static let shared = LocalDataStore()

    private let root: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        root = docs.appendingPathComponent("pokeapi_cache", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    // Controlled by AppStorage key "localCacheEnabled"
    var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: "localCacheEnabled")
    }

    func save<T: Encodable>(_ value: T, key: String) {
        guard isEnabled else { return }
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: fileURL(key), options: .atomic)
    }

    func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard isEnabled else { return nil }
        guard let data = try? Data(contentsOf: fileURL(key)) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    func exists(_ key: String) -> Bool {
        FileManager.default.fileExists(atPath: fileURL(key).path)
    }

    func clearAll() {
        try? FileManager.default.removeItem(at: root)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    var totalSizeBytes: Int64 {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: root,
                                              includingPropertiesForKeys: [.fileSizeKey],
                                              options: .skipsHiddenFiles) else { return 0 }
        return (enumerator.allObjects as? [URL] ?? []).reduce(0) { sum, url in
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            return sum + Int64(size)
        }
    }

    var totalSizeString: String {
        let bytes = totalSizeBytes
        switch bytes {
        case ..<1024:              return "\(bytes) B"
        case ..<(1024 * 1024):    return String(format: "%.1f KB", Double(bytes) / 1024)
        default:                   return String(format: "%.1f MB", Double(bytes) / (1024 * 1024))
        }
    }

    private func fileURL(_ key: String) -> URL {
        root.appendingPathComponent(key + ".json")
    }
}
