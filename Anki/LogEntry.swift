import Foundation

enum LogResult: String, Codable {
    case success
    case failure
}

struct LogEntry: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let result: LogResult
    let message: String
    let frontImageName: String?
    let backImageName: String?
    let latencyMs: Int

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        result: LogResult,
        message: String,
        frontImageName: String?,
        backImageName: String?,
        latencyMs: Int
    ) {
        self.id = id
        self.timestamp = timestamp
        self.result = result
        self.message = message
        self.frontImageName = frontImageName
        self.backImageName = backImageName
        self.latencyMs = latencyMs
    }
}
