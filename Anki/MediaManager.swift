import Foundation

enum MediaError: LocalizedError {
    case mediaPathNotFound(String)
    case copyFailed(String)

    var errorDescription: String? {
        switch self {
        case .mediaPathNotFound(let path):
            return "Anki mediaパスが見つかりません: \(path)"
        case .copyFailed(let reason):
            return "メディアコピーに失敗しました: \(reason)"
        }
    }
}

struct MediaManager {
    private let ankiBasePath = "~/Library/Application Support/Anki2"

    func discoverProfiles() -> [String] {
        let base = URL(fileURLWithPath: (ankiBasePath as NSString).expandingTildeInPath, isDirectory: true)
        guard
            let children = try? FileManager.default.contentsOfDirectory(
                at: base,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
        else {
            return ["User 1"]
        }

        let dirs = children.filter {
            (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
        }
        .filter { profileURL in
            // Only treat directories that look like real profiles.
            var isDir: ObjCBool = false
            let mediaPath = profileURL.appendingPathComponent("collection.media").path
            return FileManager.default.fileExists(atPath: mediaPath, isDirectory: &isDir) && isDir.boolValue
        }
        .map(\.lastPathComponent)
        .sorted()

        return dirs.isEmpty ? ["User 1"] : dirs
    }

    func resolveMediaDirectory(settings: AppSettings) throws -> URL {
        let path: String
        if let override = settings.mediaPathOverride, !override.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            path = (override as NSString).expandingTildeInPath
        } else {
            let requestedProfile = settings.ankiUserProfile.trimmingCharacters(in: .whitespacesAndNewlines)
            let profiles = discoverProfiles()
            let selectedProfile: String

            if profiles.contains(requestedProfile) {
                selectedProfile = requestedProfile
            } else if let firstProfile = profiles.first {
                // Locale difference (e.g. User 1 vs ユーザー 1) is common on first run.
                selectedProfile = firstProfile
            } else {
                selectedProfile = requestedProfile
            }

            path = ("\(ankiBasePath)/\(selectedProfile)/collection.media" as NSString).expandingTildeInPath
        }

        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue else {
            throw MediaError.mediaPathNotFound(path)
        }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    func copyToMedia(source: URL, role: String, settings: AppSettings) throws -> String {
        let mediaDir = try resolveMediaDirectory(settings: settings)
        let fileName = "\(UUID().uuidString)_\(role).png"
        let destination = mediaDir.appendingPathComponent(fileName)

        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: source, to: destination)
        } catch {
            throw MediaError.copyFailed(error.localizedDescription)
        }
        return fileName
    }
}
