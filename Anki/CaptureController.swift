import AppKit
import Foundation

enum CaptureError: LocalizedError {
    case cancelled
    case commandFailed(Int32)
    case outputMissing

    var errorDescription: String? {
        switch self {
        case .cancelled:
            return "キャプチャがキャンセルされました。"
        case .commandFailed(let code):
            return "スクリーンショットコマンドが失敗しました (code: \(code))。"
        case .outputMissing:
            return "キャプチャ画像を保存できませんでした。"
        }
    }
}

struct CaptureController {
    func capture(role: String) async throws -> URL {
        let output = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("\(UUID().uuidString)_\(role).png")

        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let pasteboard = NSPasteboard.general
                let previousChangeCount = pasteboard.changeCount

                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                process.arguments = ["-i", "-c", "-x"]

                do {
                    try process.run()
                } catch {
                    continuation.resume(throwing: error)
                    return
                }

                process.waitUntilExit()

                if process.terminationStatus != 0 {
                    if process.terminationStatus == 1 {
                        continuation.resume(throwing: CaptureError.cancelled)
                        return
                    }
                    continuation.resume(throwing: CaptureError.commandFailed(process.terminationStatus))
                    return
                }

                guard
                    pasteboard.changeCount != previousChangeCount,
                    let image = self.readImage(from: pasteboard),
                    self.writePNG(image: image, to: output)
                else {
                    continuation.resume(throwing: CaptureError.outputMissing)
                    return
                }
                continuation.resume(returning: output)
            }
        }
    }

    private func readImage(from pasteboard: NSPasteboard) -> NSImage? {
        if let image = NSImage(pasteboard: pasteboard) {
            return image
        }
        guard
            let data = pasteboard.data(forType: .tiff),
            let image = NSImage(data: data)
        else {
            return nil
        }
        return image
    }

    private func writePNG(image: NSImage, to destination: URL) -> Bool {
        guard
            let tiff = image.tiffRepresentation,
            let bitmap = NSBitmapImageRep(data: tiff),
            let data = bitmap.representation(using: .png, properties: [:])
        else {
            return false
        }
        do {
            try data.write(to: destination, options: .atomic)
            return true
        } catch {
            return false
        }
    }
}
