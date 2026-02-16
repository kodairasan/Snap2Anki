import AppKit
import Combine
import Foundation

@MainActor
final class AppEnvironment: ObservableObject {
    let settingsStore: SettingsStore
    let logStore: LogStore
    let pipeline: CapturePipeline
    let hotkeyManager: HotkeyManager
    let mediaManager: MediaManager

    private var cancellables: Set<AnyCancellable> = []

    init() {
        self.settingsStore = SettingsStore()
        self.logStore = LogStore()
        self.pipeline = CapturePipeline(settingsStore: settingsStore, logStore: logStore)
        self.hotkeyManager = HotkeyManager()
        self.mediaManager = MediaManager()

        hotkeyManager.start(hotkey: settingsStore.settings.hotkey) { [weak self] in
            self?.pipeline.start(trigger: .hotkey)
        }

        applyActivationPolicy(showDockIcon: settingsStore.settings.showDockIcon)

        settingsStore.$settings
            .map(\.hotkey)
            .removeDuplicates()
            .sink { [weak self] hotkey in
                self?.hotkeyManager.update(hotkey: hotkey)
            }
            .store(in: &cancellables)

        settingsStore.$settings
            .map(\.showDockIcon)
            .removeDuplicates()
            .sink { [weak self] showDockIcon in
                self?.applyActivationPolicy(showDockIcon: showDockIcon)
            }
            .store(in: &cancellables)
    }

    private func applyActivationPolicy(showDockIcon: Bool) {
        let desiredPolicy: NSApplication.ActivationPolicy = showDockIcon ? .regular : .accessory
        if NSApp.activationPolicy() != desiredPolicy {
            _ = NSApp.setActivationPolicy(desiredPolicy)
        }
    }
}
