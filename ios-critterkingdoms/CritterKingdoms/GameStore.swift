import Foundation
import SwiftUI

@Observable
final class GameStore {
    var state: GameState

    init() {
        state = SaveManager.shared.load()
        migrateOldOwnedItems()
        if state.starter != nil { startQuests() }
    }

    /// One-time migration: old saves kept owned shop items in a separate
    /// "ownedItems" UserDefaults key. Pull them into the game state so
    /// nothing a kid already bought disappears.
    private func migrateOldOwnedItems() {
        guard state.ownedItemIDs.isEmpty,
              let data = UserDefaults.standard.data(forKey: "ownedItems"),
              let old = try? JSONDecoder().decode(Set<String>.self, from: data),
              !old.isEmpty else { return }
        state.ownedItemIDs = old
        UserDefaults.standard.removeObject(forKey: "ownedItems")
        save()
    }

    func selectStarter(name: String, species: String) {
        let c = Critter(id: UUID(), name: name, species: species, friendship: 0, isStarter: true)
        state.starter = c
        state.discovered = [c]
        save()
        startQuests()
    }

    func discoverWild() {
        let wild = Critter(id: UUID(), name: "Pebble", species: "Rock Critter", friendship: 0, isStarter: false)
        if !state.discovered.contains(where: { $0.species == wild.species }) {
            state.discovered.append(wild)
            save()
        }
    }

    func discoverSecond() {
        let second = Critter(id: UUID(), name: "Pip", species: "Bug Critter", friendship: 0, isStarter: false)
        if !state.discovered.contains(where: { $0.species == second.species }) {
            state.discovered.append(second)
            save()
        }
    }

    func addFriendship(to id: UUID) {
        if let i = state.discovered.firstIndex(where: { $0.id == id }) {
            let current = state.discovered[i].friendship
            state.discovered[i].friendship = min(5, current + 1)
            // Keep the separate starter copy in sync so the Meadow sees friendship changes.
            if state.starter?.id == id {
                let newFriendship = state.discovered[i].friendship
                state.starter?.friendship = newFriendship
            }
            save()
        }
    }

    func addCoins(_ amount: Int) {
        guard amount > 0 else { return }
        state.coins += amount
        if let i = state.quests.firstIndex(where: { $0.id == "coins" && $0.progress < $0.goal }) {
            let goal = state.quests[i].goal
            let progress = state.quests[i].progress
            state.quests[i].progress = min(goal, progress + amount)
            if state.quests[i].progress >= state.quests[i].goal {
                state.coins += rewardAmount(for: "coins")
            }
        }
        save()
    }

    func spendCoins(_ amount: Int) -> Bool {
        guard state.coins >= amount else { return false }
        state.coins -= amount
        save()
        return true
    }

    func ownItem(_ id: String) {
        state.ownedItemIDs.insert(id)
        save()
    }

    func owns(_ id: String) -> Bool {
        state.ownedItemIDs.contains(id)
    }

    func claimDaily() -> Bool {
        let today = Calendar.current.startOfDay(for: Date())
        if let last = state.lastDaily, Calendar.current.isDate(last, inSameDayAs: today) { return false }
        state.lastDaily = today
        addCoins(10)
        save()
        return true
    }

    func startQuests() {
        let all = [
            Quest(id: "feed", title: "Feed your Critter 3 times", goal: 3, progress: 0, reward: "20 coins"),
            Quest(id: "play", title: "Play with the ball 3 times", goal: 3, progress: 0, reward: "20 coins"),
            Quest(id: "find", title: "Find the wild Critter", goal: 1, progress: 0, reward: "30 coins"),
            Quest(id: "build", title: "Place 2 items", goal: 2, progress: 0, reward: "15 coins"),
            Quest(id: "coins", title: "Collect 30 coins", goal: 30, progress: 0, reward: "25 coins"),
            Quest(id: "explore", title: "Visit the forest", goal: 1, progress: 0, reward: "20 coins"),
        ]
        // Add any quests this save doesn't have yet, so existing players get new quests too.
        let missing = all.filter { q in !state.quests.contains(where: { $0.id == q.id }) }
        if !missing.isEmpty {
            state.quests.append(contentsOf: missing)
            save()
        }
    }

    func rewardAmount(for questID: String) -> Int {
        switch questID {
        case "find": return 30
        case "build": return 15
        case "coins": return 25
        default: return 20
        }
    }

    func progressQuest(_ id: String) {
        if let i = state.quests.firstIndex(where: { $0.id == id && $0.progress < $0.goal }) {
            state.quests[i].progress += 1
            if state.quests[i].progress >= state.quests[i].goal {
                if id != "coins" { addCoins(rewardAmount(for: id)) }
            }
            save()
        }
    }

    func celebrateQuest(_ id: String) -> Bool {
        guard let q = state.quests.first(where: { $0.id == id }) else { return false }
        return q.progress >= q.goal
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
