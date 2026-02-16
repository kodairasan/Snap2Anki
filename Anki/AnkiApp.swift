//
//  AnkiApp.swift
//  Anki
//
//  Created by 小平航大 on 2026/02/16.
//

import SwiftUI

@main
struct Snap2AnkiApp: App {
    @StateObject private var env = AppEnvironment()

    var body: some Scene {
        MenuBarExtra("Snap2Anki", systemImage: "rectangle.stack.badge.plus") {
            MenuBarMenuView(
                pipeline: env.pipeline,
                settingsStore: env.settingsStore
            )
        }
        .menuBarExtraStyle(.menu)

        WindowGroup {
            ContentView()
                .environmentObject(env)
        }

        Window("Settings", id: "settings") {
            SettingsView(
                settingsStore: env.settingsStore,
                mediaManager: env.mediaManager,
                hotkeyManager: env.hotkeyManager
            )
        }
        .defaultSize(width: 520, height: 560)

        Window("Logs", id: "logs") {
            LogsView(logStore: env.logStore)
        }
        .defaultSize(width: 680, height: 420)
    }
}
