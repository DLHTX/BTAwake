//
//  AudioManager.swift
//  BTAwake
//
//  Created for BTAwake
//

import AVFoundation
import Foundation

class AudioManager: ObservableObject {
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    private let audioFileName = "1-second-of-silence"
    private let audioFileExtension = "mp3"
    private let interval: TimeInterval = 600 // 10 minutes in seconds
    
    @Published var isRunning = false
    
    init() {
        // macOS doesn't require AVAudioSession setup
    }
    
    func start() {
        guard !isRunning else { return }
        
        isRunning = true
        playSilentAudio()
        
        // Schedule timer to play every 10 minutes
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.playSilentAudio()
        }
    }
    
    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        audioPlayer?.stop()
    }
    
    private func playSilentAudio() {
        var audioURL: URL?
        
        // Try Bundle.module first (Swift Package Manager)
        if let moduleURL = Bundle.module.url(forResource: audioFileName, withExtension: audioFileExtension) {
            audioURL = moduleURL
        }
        // Try Bundle.module with full filename
        else if let moduleURL = Bundle.module.url(forResource: "\(audioFileName).\(audioFileExtension)", withExtension: nil) {
            audioURL = moduleURL
        }
        // Try direct path in bundle
        else {
            let bundlePath = Bundle.module.bundlePath
            let directPath = (bundlePath as NSString).appendingPathComponent("\(audioFileName).\(audioFileExtension)")
            if FileManager.default.fileExists(atPath: directPath) {
                audioURL = URL(fileURLWithPath: directPath)
            }
        }
        
        // Fallback to Bundle.main (Xcode app bundle)
        if audioURL == nil {
            if let mainURL = Bundle.main.url(forResource: audioFileName, withExtension: audioFileExtension) {
                audioURL = mainURL
            }
        }
        
        guard let url = audioURL else {
            print("Audio file not found")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.volume = 0.0 // Ensure silent playback
            audioPlayer?.play()
        } catch {
            print("Failed to play audio: \(error)")
        }
    }
    
    deinit {
        stop()
    }
}
