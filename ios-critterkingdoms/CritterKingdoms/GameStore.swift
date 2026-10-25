import Foundation
import SwiftUI

@Observable
final class GameStore {
    var state: GameState

    init() {
        state = SaveManager.shared.load()
    }

    func selectStarter(name: String, species: String) {
        let c = Critter(id: UUID(), name: name, species: species, friendship: 0, isStarter: true)
        state.starter = c
        state.discovered = [c]
        save()
    }

    func discoverWild() {
        let wild = Critter(id: UUID(), name: "Pebble", species: "Rock Critter", friendship: 0, isStarter: false)
        if !state.discovered.contains(where: { $0.species == wild.species }) {
            state.discovered.append(wild)
            save()
        }
    }

    func addFriendship(to id: UUID) {
        if let i = state.discovered.firstIndex(where: { $0.id == id }) {
            state.discovered[i].friendship = min(5, state.discovered[i].friendship + 1)
            save()
        }
    }

    func unlocks(for id: UUID) -> [String] {
        guard let c = state.discovered.first(where: { $0.id == id }) else { return [] }
        var list: [String] = []
        if c.friendship >= 1 { list.append("Happy bounce") }
        if c.friendship >= 3 { list.append("Sparkle emote") }
        if c.friendship >= 5 { list.append("Heart trail") }
        return list
    }

    func place(kind: String, x: Double, y: Double) {
        state.placed.append(PlacedItem(id: UUID(), kind: kind, x: x, y: y))
        save()
    }

    func undo() {
        if !state.placed.isEmpty { state.placed.removeLast(); save() }
    }

    func save() { SaveManager.shared.save(state) }
}
