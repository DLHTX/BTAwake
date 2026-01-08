//
//  LaunchAgentManager.swift
//  BTAwake
//
//  Created for BTAwake
//

import Foundation

class LaunchAgentManager: ObservableObject {
    private let plistName = "com.btawake.launcher.plist"
    
    @Published var isLaunchAtLoginEnabled: Bool
    
    init() {
        let exists = FileManager.default.fileExists(
            atPath: FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/LaunchAgents")
                .appendingPathComponent("com.btawake.launcher.plist")
                .path
        )
        self.isLaunchAtLoginEnabled = exists
    }
    
    private func updateLaunchAtLogin(_ enabled: Bool) {
        if enabled {
            enableLaunchAtLogin()
        } else {
            disableLaunchAtLogin()
        }
    }
    
    private var launchAgentURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents")
            .appendingPathComponent(plistName)
    }
    
    private var appBundleURL: URL {
        Bundle.main.bundleURL
    }
    
    private var executablePath: String {
        if let executablePath = Bundle.main.executablePath {
            return executablePath
        }
        // Fallback for development
        return appBundleURL.appendingPathComponent("Contents/MacOS/BTAwake").path
    }
    
    private func checkLaunchAgentExists() -> Bool {
        return FileManager.default.fileExists(atPath: launchAgentURL.path)
    }
    
    func setLaunchAtLogin(_ enabled: Bool) {
        isLaunchAtLoginEnabled = enabled
        updateLaunchAtLogin(enabled)
    }
    
    func enableLaunchAtLogin() {
        let plistContent = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
            <key>Label</key>
            <string>com.btawake.launcher</string>
            <key>ProgramArguments</key>
            <array>
                <string>\(executablePath)</string>
            </array>
            <key>RunAtLoad</key>
            <true/>
            <key>KeepAlive</key>
            <false/>
        </dict>
        </plist>
        """
        
        // Create LaunchAgents directory if it doesn't exist
        let launchAgentsDir = launchAgentURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: launchAgentsDir.path) {
            try? FileManager.default.createDirectory(at: launchAgentsDir, withIntermediateDirectories: true)
        }
        
        // Write plist file
        do {
            try plistContent.write(to: launchAgentURL, atomically: true, encoding: .utf8)
            
            // Load the launch agent
            let process = Process()
            process.launchPath = "/bin/launchctl"
            process.arguments = ["load", launchAgentURL.path]
            try process.run()
            process.waitUntilExit()
        } catch {
            print("Failed to enable launch at login: \(error)")
        }
    }
    
    func disableLaunchAtLogin() {
        // Unload the launch agent
        let unloadProcess = Process()
        unloadProcess.launchPath = "/bin/launchctl"
        unloadProcess.arguments = ["unload", launchAgentURL.path]
        try? unloadProcess.run()
        unloadProcess.waitUntilExit()
        
        // Remove plist file
        try? FileManager.default.removeItem(at: launchAgentURL)
    }
}
