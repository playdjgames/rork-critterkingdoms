import Foundation

struct Critter: Identifiable, Codable {
    let id: UUID
    var name: String
    var species: String
    var friendship: Int
    var isStarter: Bool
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
}

enum ItemKind {
    static let tree = "tree"
    static let rock = "rock"
    static let toy = "toy"
}
