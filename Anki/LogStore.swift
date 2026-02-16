import Combine
import Foundation

@MainActor
final class LogStore: ObservableObject {
    @Published private(set) var entries: [LogEntry]

    private let defaults: UserDefaults
    private let key = "anki_menu_logs_v1"
    private let limit = 100

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if
            let data = defaults.data(forKey: key),
            let decoded = try? JSONDecoder().decode([LogEntry].self, from: data)
        {
            entries = decoded
        } else {
            entries = []
        }
    }

    func append(_ entry: LogEntry) {
        entries.insert(entry, at: 0)
        if entries.count > limit {
            entries = Array(entries.prefix(limit))
        }
        save()
    }

    private func save() {
        guard let encoded = try? JSONEncoder().encode(entries) else { return }
        defaults.set(encoded, forKey: key)
    }
}
