import Foundation

enum AppStatus: Equatable {
    case idle
    case capturingFront
    case waitingForBackCapture
    case capturingBack
    case savingMedia
    case sendingToAnki
    case success(String)
    case failed(String)

    var label: String {
        switch self {
        case .idle:
            return "Idle"
        case .capturingFront:
            return "Capturing #1"
        case .waitingForBackCapture:
            return "Ready for #2"
        case .capturingBack:
            return "Capturing #2"
        case .savingMedia:
            return "Saving media"
        case .sendingToAnki:
            return "Sending"
        case .success(let message):
            return "Success: \(message)"
        case .failed(let message):
            return "Failed: \(message)"
        }
    }

    var isBusy: Bool {
        switch self {
        case .idle, .waitingForBackCapture, .success, .failed:
            return false
        default:
            return true
        }
    }
}
