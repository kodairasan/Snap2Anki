import SwiftUI

struct LogsView: View {
    @ObservedObject var logStore: LogStore

    private let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading) {
            Text("直近ログ")
                .font(.headline)

            List(logStore.entries) { entry in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(formatter.string(from: entry.timestamp))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(entry.result == .success ? "Success" : "Failure")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(entry.result == .success ? .green : .red)
                    }
                    Text(entry.message)
                    Text("front: \(entry.frontImageName ?? "-"), back: \(entry.backImageName ?? "-"), \(entry.latencyMs)ms")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .frame(minWidth: 680, minHeight: 420)
    }
}
