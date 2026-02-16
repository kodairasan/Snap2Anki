import AppKit
import Carbon
import Combine
import Foundation

@MainActor
final class HotkeyManager: ObservableObject {
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var currentHotkey: HotkeyDefinition = .default
    private var handler: (() -> Void)?
    private var lastTriggeredAt: TimeInterval = 0
    private let triggerDebounceSeconds: TimeInterval = 0.35

    func start(hotkey: HotkeyDefinition, handler: @escaping () -> Void) {
        self.currentHotkey = hotkey
        self.handler = handler

        if globalMonitor == nil {
            globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
                self?.handle(event: event)
            }
        }
        if localMonitor == nil {
            localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                self?.handle(event: event)
                return event
            }
        }
    }

    func update(hotkey: HotkeyDefinition) {
        currentHotkey = hotkey
    }

    func stop() {
        if let globalMonitor {
            NSEvent.removeMonitor(globalMonitor)
            self.globalMonitor = nil
        }
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
    }

    func conflictWarning(for hotkey: HotkeyDefinition) -> String? {
        let mods = hotkey.modifiers
        if mods == UInt32(cmdKey | shiftKey) {
            switch Int(hotkey.keyCode) {
            case kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5:
                return "macOSの既定スクリーンショットショートカットと衝突する可能性があります。"
            default:
                break
            }
        }
        return nil
    }

    private func handle(event: NSEvent) {
        if event.isARepeat { return }

        let incoming = HotkeyDefinition.from(event: event)
        guard incoming.keyCode == currentHotkey.keyCode else { return }
        guard incoming.modifiers == currentHotkey.modifiers else { return }

        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastTriggeredAt > triggerDebounceSeconds else { return }
        lastTriggeredAt = now

        handler?()
    }
}
