import Foundation

enum AnkiClientError: LocalizedError {
    case ankiConnectUnavailable
    case modelNotFound
    case fieldNotFound
    case requestFailed(String)
    case unexpectedResponse

    init(errorText: String) {
        let lower = errorText.lowercased()
        if lower.contains("model was not found") {
            self = .modelNotFound
        } else if lower.contains("field was not found") {
            self = .fieldNotFound
        } else {
            self = .requestFailed(errorText)
        }
    }

    var errorDescription: String? {
        switch self {
        case .ankiConnectUnavailable:
            return "AnkiConnectに接続できません。Anki起動とアドオン導入を確認してください。"
        case .modelNotFound:
            return "モデル名が見つかりません。設定を確認してください。"
        case .fieldNotFound:
            return "フィールド名が見つかりません。Front/Back設定を確認してください。"
        case .requestFailed(let message):
            return "Anki登録に失敗しました: \(message)"
        case .unexpectedResponse:
            return "AnkiConnectの応答が不正です。"
        }
    }
}

struct AnkiClient {
    private struct AnkiRequest<T: Encodable>: Encodable {
        let action: String
        let version: Int
        let params: T
    }

    private struct AddNoteParams: Encodable {
        let note: NotePayload
    }

    private struct NotePayload: Encodable {
        let deckName: String
        let modelName: String
        let fields: [String: String]
        let options: [String: Bool]
        let tags: [String]
    }

    private struct AnkiResponse<T: Decodable>: Decodable {
        let result: T?
        let error: String?
    }

    func addNote(settings: AppSettings, frontImageName: String, backImageName: String?) async throws -> Int {
        guard let url = URL(string: "http://localhost:8765") else {
            throw AnkiClientError.unexpectedResponse
        }

        var fields: [String: String] = [
            settings.frontField: #"<img src="\#(frontImageName)">"#
        ]
        let backHTML = backImageName.map { #"<img src="\#($0)">"# } ?? ""
        fields[settings.backField] = backHTML

        let payload = AnkiRequest(
            action: "addNote",
            version: 6,
            params: AddNoteParams(
                note: NotePayload(
                    deckName: settings.deckName,
                    modelName: settings.modelName,
                    fields: fields,
                    options: ["allowDuplicate": settings.allowDuplicate],
                    tags: ["menu-auto-capture"]
                )
            )
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 8
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(payload)

        let data: Data
        do {
            let response = try await URLSession.shared.data(for: request)
            data = response.0
        } catch {
            throw AnkiClientError.ankiConnectUnavailable
        }

        let decoded = try JSONDecoder().decode(AnkiResponse<Int>.self, from: data)
        if let error = decoded.error {
            throw AnkiClientError(errorText: error)
        }
        guard let noteId = decoded.result else {
            throw AnkiClientError.unexpectedResponse
        }
        return noteId
    }
}
