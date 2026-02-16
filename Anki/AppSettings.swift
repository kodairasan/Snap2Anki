import AppKit
import Carbon
import Foundation

enum CancelBehavior: String, Codable, CaseIterable, Identifiable {
    case abortAll
    case createFrontOnly

    var id: String { rawValue }

    var label: String {
        switch self {
        case .abortAll:
            return "中止する"
        case .createFrontOnly:
            return "表だけ作成する"
        }
    }
}

struct HotkeyDefinition: Codable, Equatable {
    var keyCode: UInt16
    var modifiers: UInt32

    static let `default` = HotkeyDefinition(
        keyCode: UInt16(kVK_ANSI_A),
        modifiers: UInt32(optionKey | cmdKey)
    )

    var displayString: String {
        var parts: [String] = []
        if modifiers & UInt32(cmdKey) != 0 { parts.append("⌘") }
        if modifiers & UInt32(optionKey) != 0 { parts.append("⌥") }
        if modifiers & UInt32(controlKey) != 0 { parts.append("⌃") }
        if modifiers & UInt32(shiftKey) != 0 { parts.append("⇧") }
        parts.append(Self.keyCodeToString(keyCode))
        return parts.joined()
    }

    static func from(event: NSEvent) -> HotkeyDefinition {
        let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
        var carbonFlags: UInt32 = 0
        if flags.contains(.command) { carbonFlags |= UInt32(cmdKey) }
        if flags.contains(.option) { carbonFlags |= UInt32(optionKey) }
        if flags.contains(.control) { carbonFlags |= UInt32(controlKey) }
        if flags.contains(.shift) { carbonFlags |= UInt32(shiftKey) }
        return HotkeyDefinition(keyCode: UInt16(event.keyCode), modifiers: carbonFlags)
    }

    private static func keyCodeToString(_ keyCode: UInt16) -> String {
        let map: [UInt16: String] = [
            UInt16(kVK_ANSI_A): "A", UInt16(kVK_ANSI_B): "B", UInt16(kVK_ANSI_C): "C",
            UInt16(kVK_ANSI_D): "D", UInt16(kVK_ANSI_E): "E", UInt16(kVK_ANSI_F): "F",
            UInt16(kVK_ANSI_G): "G", UInt16(kVK_ANSI_H): "H", UInt16(kVK_ANSI_I): "I",
            UInt16(kVK_ANSI_J): "J", UInt16(kVK_ANSI_K): "K", UInt16(kVK_ANSI_L): "L",
            UInt16(kVK_ANSI_M): "M", UInt16(kVK_ANSI_N): "N", UInt16(kVK_ANSI_O): "O",
            UInt16(kVK_ANSI_P): "P", UInt16(kVK_ANSI_Q): "Q", UInt16(kVK_ANSI_R): "R",
            UInt16(kVK_ANSI_S): "S", UInt16(kVK_ANSI_T): "T", UInt16(kVK_ANSI_U): "U",
            UInt16(kVK_ANSI_V): "V", UInt16(kVK_ANSI_W): "W", UInt16(kVK_ANSI_X): "X",
            UInt16(kVK_ANSI_Y): "Y", UInt16(kVK_ANSI_Z): "Z",
            UInt16(kVK_ANSI_0): "0", UInt16(kVK_ANSI_1): "1", UInt16(kVK_ANSI_2): "2",
            UInt16(kVK_ANSI_3): "3", UInt16(kVK_ANSI_4): "4", UInt16(kVK_ANSI_5): "5",
            UInt16(kVK_ANSI_6): "6", UInt16(kVK_ANSI_7): "7", UInt16(kVK_ANSI_8): "8",
            UInt16(kVK_ANSI_9): "9"
        ]

        if let value = map[keyCode] {
            return value
        }

        switch Int(keyCode) {
        case kVK_Space:
            return "Space"
        case kVK_Return:
            return "Return"
        case kVK_Escape:
            return "Esc"
        default:
            return "Key\(keyCode)"
        }
    }
}

struct AppSettings: Codable, Equatable {
    var deckName: String
    var modelName: String
    var frontField: String
    var backField: String
    var allowDuplicate: Bool
    var hotkey: HotkeyDefinition
    var cancelBehavior: CancelBehavior
    var ankiUserProfile: String
    var mediaPathOverride: String?
    var showDockIcon: Bool

    static let `default` = AppSettings(
        deckName: "デフォルト",
        modelName: "Basic",
        frontField: "Front",
        backField: "Back",
        allowDuplicate: true,
        hotkey: .default,
        cancelBehavior: .abortAll,
        ankiUserProfile: "User 1",
        mediaPathOverride: nil,
        showDockIcon: false
    )
}
