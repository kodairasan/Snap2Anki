import AppKit
import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore
    let mediaManager: MediaManager
    let hotkeyManager: HotkeyManager

    @State private var availableProfiles: [String] = []

    var body: some View {
        Form {
            Section("Anki") {
                TextField("Deck Name", text: binding(\.deckName))
                TextField("Model Name", text: binding(\.modelName))
                TextField("Front Field Name", text: binding(\.frontField))
                TextField("Back Field Name", text: binding(\.backField))
                Toggle("Allow Duplicate", isOn: binding(\.allowDuplicate))
            }

            Section("Capture") {
                Picker("On Cancel Behavior", selection: binding(\.cancelBehavior)) {
                    ForEach(CancelBehavior.allCases) { behavior in
                        Text(behavior.label).tag(behavior)
                    }
                }
                Toggle("Dockに表示する", isOn: binding(\.showDockIcon))
            }

            Section("Hotkey") {
                HotkeyRecorder(hotkey: binding(\.hotkey))
                if let warning = hotkeyManager.conflictWarning(for: settingsStore.settings.hotkey) {
                    Text(warning)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Section("Media Path") {
                Picker("Anki User Profile", selection: binding(\.ankiUserProfile)) {
                    ForEach(availableProfiles, id: \.self) { profile in
                        Text(profile).tag(profile)
                    }
                }
                .onAppear {
                    availableProfiles = mediaManager.discoverProfiles()
                    if availableProfiles.isEmpty {
                        availableProfiles = ["User 1"]
                    }
                    if !availableProfiles.contains(settingsStore.settings.ankiUserProfile),
                       let first = availableProfiles.first {
                        settingsStore.settings.ankiUserProfile = first
                    }
                }

                Toggle(
                    "Media path auto-detect",
                    isOn: Binding(
                        get: { settingsStore.settings.mediaPathOverride?.isEmpty ?? true },
                        set: { enabled in
                            settingsStore.settings.mediaPathOverride = enabled ? nil : ""
                        }
                    )
                )

                if !(settingsStore.settings.mediaPathOverride?.isEmpty ?? true) {
                    TextField(
                        "Manual Media Path",
                        text: Binding(
                            get: { settingsStore.settings.mediaPathOverride ?? "" },
                            set: { settingsStore.settings.mediaPathOverride = $0 }
                        )
                    )
                }
            }
        }
        .padding()
        .frame(width: 520)
    }

    private func binding<T>(_ keyPath: WritableKeyPath<AppSettings, T>) -> Binding<T> {
        Binding(
            get: { settingsStore.settings[keyPath: keyPath] },
            set: { settingsStore.settings[keyPath: keyPath] = $0 }
        )
    }
}

private struct HotkeyRecorder: View {
    @Binding var hotkey: HotkeyDefinition
    @State private var isRecording = false
    @State private var localMonitor: Any?

    var body: some View {
        HStack {
            Text("Current: \(hotkey.displayString)")
                .font(.body.monospaced())
            Spacer()
            Button(isRecording ? "Press keys..." : "Record Hotkey") {
                isRecording.toggle()
            }
            .buttonStyle(.borderedProminent)
        }
        .onChange(of: isRecording) { _, newValue in
            if newValue {
                startMonitoring()
            } else {
                stopMonitoring()
            }
        }
        .onDisappear {
            stopMonitoring()
        }
    }

    private func startMonitoring() {
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let def = HotkeyDefinition.from(event: event)
            guard def.modifiers != 0 else { return nil }
            hotkey = def
            isRecording = false
            return nil
        }
    }

    private func stopMonitoring() {
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
    }
}
