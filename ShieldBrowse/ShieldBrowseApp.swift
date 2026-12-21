import SwiftUI
import AVFoundation

@main
struct ShieldBrowseApp: App {
    init() {
        configureBackgroundAudio()
    }

    var body: some Scene {
        WindowGroup {
            BrowserView()
        }
    }

    private func configureBackgroundAudio() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            // Audio session activation will retry automatically when media plays
        }
    }
}
