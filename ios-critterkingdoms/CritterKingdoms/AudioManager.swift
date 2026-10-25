import AVFoundation
import SwiftUI

final class AudioManager {
    static let shared = AudioManager()
    private var music: AVAudioPlayer?
    /// Sound effects are loaded once and reused, so stepping on things never re-reads files mid-game.
    private var effects: [String: AVAudioPlayer] = [:]
    private var sessionReady = false

    /// Ambient session: plays alongside other audio and never interrupts or throws mid-game.
    private func prepareSession() {
        guard !sessionReady else { return }
        sessionReady = true
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("[Audio] session setup failed: \(error)")
        }
    }

    func playMusic() {
        // Respect the Music toggle saved in UserDefaults (via SaveManager).
        guard SaveManager.shared.load().musicOn else { return }
        prepareSession()
        // Missing, empty, or unreadable file: silently do nothing.
        guard let url = Bundle.main.url(forResource: "meadow", withExtension: "mp3") else { return }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            music?.stop()
            player.numberOfLoops = -1
            player.volume = 0.3
            player.prepareToPlay()
            player.play()
            music = player
        } catch {
            print("[Audio] music failed: \(error)")
        }
    }

    func stopMusic() { music?.stop() }

    func playSFX(_ name: String) {
        // Respect the Sound Effects toggle saved in UserDefaults (via SaveManager).
        guard SaveManager.shared.load().sfxOn else { return }
        prepareSession()
        guard let player = effect(named: name) else { return }
        player.currentTime = 0
        player.play()
    }

    private func effect(named name: String) -> AVAudioPlayer? {
        if let cached = effects[name] { return cached }
        // Missing, empty, or unreadable file: silently do nothing.
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return nil }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = 0.6
            player.prepareToPlay()
            effects[name] = player
            return player
        } catch {
            print("[Audio] sfx \(name) failed: \(error)")
            return nil
        }
    }

    func playQuestComplete() {
        playSFX("boing")
    }
}
