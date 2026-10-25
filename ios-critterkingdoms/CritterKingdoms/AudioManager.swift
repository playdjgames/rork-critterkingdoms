import AVFoundation
import SwiftUI

final class AudioManager {
    static let shared = AudioManager()
    private var music: AVAudioPlayer?
    private var sfx: AVAudioPlayer?

    func playMusic() {
        // Missing, empty, or unreadable file: silently do nothing.
        guard let url = Bundle.main.url(forResource: "meadow", withExtension: "mp3"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        music?.stop()
        player.numberOfLoops = -1
        player.volume = 0.3
        player.play()
        music = player
    }

    func stopMusic() { music?.stop() }

    func playSFX(_ name: String) {
        // Missing, empty, or unreadable file: silently do nothing.
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.volume = 0.6
        player.play()
        sfx = player
    }

    func playQuestComplete() {
        playSFX("boing")
    }
}
