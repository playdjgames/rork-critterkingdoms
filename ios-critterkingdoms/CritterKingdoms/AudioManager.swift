import AVFoundation
import SwiftUI

final class AudioManager {
    static let shared = AudioManager()
    private var music: AVAudioPlayer?
    private var sfx: AVAudioPlayer?

    func playMusic() {
        guard let url = Bundle.main.url(forResource: "meadow", withExtension: "mp3") else { return }
        music = try? AVAudioPlayer(contentsOf: url)
        music?.numberOfLoops = -1
        music?.volume = 0.3
        music?.play()
    }

    func stopMusic() { music?.stop() }

    func playSFX(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return }
        sfx = try? AVAudioPlayer(contentsOf: url)
        sfx?.volume = 0.6
        sfx?.play()
    }
}
