import Foundation

struct Critter: Identifiable, Codable {
    let id: UUID
    var name: String
    var species: String
    var friendship: Int
    var isStarter: Bool
    var outfit: String?
}

struct PlacedItem: Identifiable, Codable {
    let id: UUID
    var kind: String
    var x: Double
    var y: Double
}

struct GameState: Codable {
    var starter: Critter?
    var discovered: [Critter]
    var placed: [PlacedItem]
    var musicOn: Bool
    var sfxOn: Bool
    var coins: Int
    var quests: [Quest]
    var lastDaily: Date?
    var ownedItemIDs: Set<String> = []
}

// Keeps older saves (without coins/quests) loading instead of resetting progress.
extension GameState {
    private enum CodingKeys: String, CodingKey {
        case starter, discovered, placed, musicOn, sfxOn, coins, quests, lastDaily, ownedItemIDs
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        starter = try c.decodeIfPresent(Critter.self, forKey: .starter)
        discovered = try c.decodeIfPresent([Critter].self, forKey: .discovered) ?? []
        placed = try c.decodeIfPresent([PlacedItem].self, forKey: .placed) ?? []
        musicOn = try c.decodeIfPresent(Bool.self, forKey: .musicOn) ?? true
        sfxOn = try c.decodeIfPresent(Bool.self, forKey: .sfxOn) ?? true
        coins = try c.decodeIfPresent(Int.self, forKey: .coins) ?? 0
        quests = try c.decodeIfPresent([Quest].self, forKey: .quests) ?? []
        lastDaily = try c.decodeIfPresent(Date.self, forKey: .lastDaily)
        ownedItemIDs = try c.decodeIfPresent(Set<String>.self, forKey: .ownedItemIDs) ?? []
    }
}

struct Quest: Identifiable, Codable {
    let id: String
    var title: String
    var goal: Int
    var progress: Int
    var reward: String
}

enum ItemKind {
    static let tree = "tree"
    static let rock = "rock"
    static let toy = "toy"
}
