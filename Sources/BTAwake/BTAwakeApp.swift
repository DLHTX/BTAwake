//
//  BTAwakeApp.swift
//  BTAwake
//
//  Created for BTAwake
//

import SwiftUI

@main
struct BTAwakeApp: App {
    @StateObject private var audioManager = AudioManager()
    @StateObject private var launchAgentManager = LaunchAgentManager()
    
    var body: some Scene {
        MenuBarExtra("BTAwake", systemImage: "speaker.wave.3") {
            ContentView()
                .environmentObject(audioManager)
                .environmentObject(launchAgentManager)
        }
        .menuBarExtraStyle(.window)
    }
}
