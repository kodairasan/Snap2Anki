import ApplicationServices
import CoreGraphics
import Foundation

enum PermissionError: LocalizedError {
    case screenRecordingDenied
    case accessibilityDenied

    var errorDescription: String? {
        switch self {
        case .screenRecordingDenied:
            return "画面収録権限が必要です。システム設定で許可してください。"
        case .accessibilityDenied:
            return "アクセシビリティ権限が必要です。システム設定で許可してください。"
        }
    }
}

struct PermissionsManager {
    func ensureScreenRecordingPermission() -> Bool {
        if CGPreflightScreenCaptureAccess() {
            return true
        }
        return CGRequestScreenCaptureAccess()
    }

    func isAccessibilityTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    func promptAccessibilityIfNeeded() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }
}
