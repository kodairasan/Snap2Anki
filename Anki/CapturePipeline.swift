import Combine
import Foundation

enum CaptureTrigger {
    case manual
    case hotkey
}

@MainActor
final class CapturePipeline: ObservableObject {
    @Published private(set) var status: AppStatus = .idle
    @Published private(set) var isRunning = false

    private let settingsStore: SettingsStore
    private let logStore: LogStore
    private let captureController = CaptureController()
    private let mediaManager = MediaManager()
    private let ankiClient = AnkiClient()
    private let permissionsManager = PermissionsManager()
    private let notificationManager = NotificationManager()
    private var pendingFrontTempURL: URL?
    private var sessionStartedAt: Date?

    init(settingsStore: SettingsStore, logStore: LogStore) {
        self.settingsStore = settingsStore
        self.logStore = logStore
    }

    func start(trigger: CaptureTrigger) {
        switch status {
        case .waitingForBackCapture:
            continueBackCapture()
        case .idle, .success, .failed:
            beginFrontCapture(trigger: trigger)
        default:
            return
        }
    }

    private func beginFrontCapture(trigger: CaptureTrigger) {
        guard !isRunning else { return }
        isRunning = true
        let startTime = Date()

        Task {
            var frontTempURL: URL?
            do {
                if trigger == .hotkey, !permissionsManager.isAccessibilityTrusted() {
                    permissionsManager.promptAccessibilityIfNeeded()
                }

                guard permissionsManager.ensureScreenRecordingPermission() else {
                    throw PermissionError.screenRecordingDenied
                }

                status = .capturingFront
                frontTempURL = try await captureController.capture(role: "front")
                pendingFrontTempURL = frontTempURL
                sessionStartedAt = startTime
                status = .waitingForBackCapture
                notificationManager.notify(
                    title: "1枚目を保存しました",
                    body: "回答を表示して、もう一度 Start/ホットキー を押してください。"
                )
            } catch {
                cleanup(url: frontTempURL)
                handleFailure(
                    error: error,
                    startTime: startTime,
                    frontImageName: nil,
                    backImageName: nil
                )
                clearSession()
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                status = .idle
            }
            isRunning = false
        }
    }

    private func continueBackCapture() {
        guard !isRunning else { return }
        guard let frontTempURL = pendingFrontTempURL else {
            status = .failed("1枚目のキャプチャが見つかりません。最初からやり直してください。")
            Task {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                status = .idle
            }
            return
        }

        isRunning = true
        Task {
            let startTime = sessionStartedAt ?? Date()
            var backTempURL: URL?
            var frontImageName: String?
            var backImageName: String?

            do {
                status = .capturingBack
                do {
                    backTempURL = try await captureController.capture(role: "back")
                } catch CaptureError.cancelled where settingsStore.settings.cancelBehavior == .createFrontOnly {
                    backTempURL = nil
                }

                status = .savingMedia
                frontImageName = try mediaManager.copyToMedia(
                    source: frontTempURL,
                    role: "front",
                    settings: settingsStore.settings
                )
                if let backTempURL {
                    backImageName = try mediaManager.copyToMedia(
                        source: backTempURL,
                        role: "back",
                        settings: settingsStore.settings
                    )
                }

                status = .sendingToAnki
                _ = try await ankiClient.addNote(
                    settings: settingsStore.settings,
                    frontImageName: frontImageName!,
                    backImageName: backImageName
                )

                let latency = Int(Date().timeIntervalSince(startTime) * 1000)
                logStore.append(
                    LogEntry(
                        result: .success,
                        message: "デッキ \(settingsStore.settings.deckName) に追加完了",
                        frontImageName: frontImageName,
                        backImageName: backImageName,
                        latencyMs: latency
                    )
                )
                status = .success("カード追加完了")
                notificationManager.notify(
                    title: "Anki登録完了",
                    body: "デッキ \(settingsStore.settings.deckName) に追加しました。"
                )
            } catch {
                handleFailure(
                    error: error,
                    startTime: startTime,
                    frontImageName: frontImageName,
                    backImageName: backImageName
                )
            }

            cleanup(url: frontTempURL)
            cleanup(url: backTempURL)
            clearSession()
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            status = .idle
            isRunning = false
        }
    }

    private func handleFailure(
        error: Error,
        startTime: Date,
        frontImageName: String?,
        backImageName: String?
    ) {
        let message = error.localizedDescription
        let latency = Int(Date().timeIntervalSince(startTime) * 1000)
        logStore.append(
            LogEntry(
                result: .failure,
                message: message,
                frontImageName: frontImageName,
                backImageName: backImageName,
                latencyMs: latency
            )
        )
        status = .failed(message)
        notificationManager.notify(title: "Anki登録失敗", body: message)
    }

    private func clearSession() {
        pendingFrontTempURL = nil
        sessionStartedAt = nil
    }

    private func cleanup(url: URL?) {
        guard let url else { return }
        try? FileManager.default.removeItem(at: url)
    }
}
