//
//  ContentView.swift
//  BTAwake
//
//  Created for BTAwake
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var audioManager: AudioManager
    @EnvironmentObject var launchAgentManager: LaunchAgentManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("BTAwake")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Prevents Bluetooth speakers from auto-disconnecting")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Divider()
            
            // Launch at Login Toggle
            HStack {
                Text("Launch at Login:")
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Toggle("", isOn: Binding(
                    get: { launchAgentManager.isLaunchAtLoginEnabled },
                    set: { launchAgentManager.setLaunchAtLogin($0) }
                ))
                .toggleStyle(.switch)
            }
            .padding(.horizontal)
            
            // Status
            HStack {
                Text("Status:")
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(audioManager.isRunning ? "Running" : "Stopped")
                    .foregroundColor(audioManager.isRunning ? .green : .gray)
            }
            .padding(.horizontal)
            
            Divider()
            
            // Control Buttons
            HStack(spacing: 10) {
                if audioManager.isRunning {
                    Button("Stop") {
                        audioManager.stop()
                    }
                    .buttonStyle(.bordered)
                } else {
                    Button("Start") {
                        audioManager.start()
                    }
                    .buttonStyle(.borderedProminent)
                }
                
                Button("Quit") {
                    audioManager.stop()
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal)
        }
        .padding(20)
        .frame(width: 300)
        .onAppear {
            // Auto-start when app launches
            if !audioManager.isRunning {
                audioManager.start()
            }
        }
    }
}
