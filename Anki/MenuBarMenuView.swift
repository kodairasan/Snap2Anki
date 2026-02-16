import AppKit
import SwiftUI

struct MenuBarMenuView: View {
    @Environment(\.openWindow) private var openWindow

    @ObservedObject var pipeline: CapturePipeline
    @ObservedObject var settingsStore: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(actionTitle) {
                pipeline.start(trigger: .manual)
            }
            .disabled(pipeline.isRunning)

            Text("Status: \(pipeline.status.label)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Divider()

            Button {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "settings")
            } label: {
                Label("Settings…", systemImage: "gear")
            }

            Button("View Logs…") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "logs")
            }

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(10)
        .frame(width: 320)
    }

    private var actionTitle: String {
        if pipeline.status == .waitingForBackCapture {
            return "Capture Back Now (Hotkey: \(settingsStore.settings.hotkey.displayString))"
        }
        return "Start Capture (Hotkey: \(settingsStore.settings.hotkey.displayString))"
    }
}
