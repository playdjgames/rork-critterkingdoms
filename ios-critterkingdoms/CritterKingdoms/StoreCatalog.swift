import Foundation

struct StoreItem: Identifiable {
    let id: String
    let name: String
    let detail: String
    let price: String
    let category: String
}

enum StoreCatalog {
    static let items: [StoreItem] = [
        StoreItem(id: "critters.dragon", name: "Dragon Friends Pack", detail: "Three new dragon Critters", price: "$1.99", category: "Critters"),
        StoreItem(id: "critters.ocean", name: "Ocean Critters Pack", detail: "Four water Critters", price: "$1.99", category: "Critters"),
        StoreItem(id: "outfits.pirate", name: "Pirate Outfit Pack", detail: "Hats and costumes for any Critter", price: "$0.99", category: "Outfits"),
        StoreItem(id: "outfits.space", name: "Space Explorer Pack", detail: "Astronaut suits and helmets", price: "$1.99", category: "Outfits"),
        StoreItem(id: "decor.candy", name: "Candy Decorations", detail: "Sweet trees and candy rocks", price: "$0.99", category: "Decor"),
        StoreItem(id: "habitat.castle", name: "Castle Habitat", detail: "Stone walls and towers", price: "$2.99", category: "Habitats"),
        StoreItem(id: "vehicle.boat", name: "Small Boat", detail: "Ride the river", price: "$1.99", category: "Vehicles"),
        StoreItem(id: "world.dino", name: "Dino Valley", detail: "New world with dinosaur Critters", price: "$4.99", category: "Worlds")
    ]
}
