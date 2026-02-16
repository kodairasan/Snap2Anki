//
//  ContentView.swift
//  Anki
//
//  Created by 小平航大 on 2026/02/16.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var env: AppEnvironment

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Anki MenuBar Capture")
                .font(.title2.bold())
            Text("このアプリはメニューバー常駐です。メニューバーのアイコンから Start Capture を実行してください。")
                .foregroundStyle(.secondary)
            Text("1枚目撮影後は回答を表示して、もう一度同じ操作で2枚目を撮影します。")
                .foregroundStyle(.secondary)
            Text("現在のホットキー: \(env.settingsStore.settings.hotkey.displayString)")
                .font(.body.monospaced())
        }
        .padding()
        .frame(minWidth: 520, minHeight: 180)
    }
}

#Preview {
    ContentView()
}
