import Foundation

final class SaveManager {
    static let shared = SaveManager()
    private let key = "critterKingdomsState"

    func load() -> GameState {
        guard let data = UserDefaults.standard.data(forKey: key),
              let state = try? JSONDecoder().decode(GameState.self, from: data) else {
            return GameState(starter: nil, discovered: [], placed: [], musicOn: true, sfxOn: true, coins: 0, quests: [])
        }
        return state
    }

    func save(_ state: GameState) {
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
