import Foundation

struct StoreItem: Identifiable {
    let id: String
    let name: String
    let detail: String
    let category: String
    let coinPrice: Int?
}

enum StoreCatalog {
    static let items: [StoreItem] = [
        // Simple things — coins only
        StoreItem(id: "simple.hat", name: "Basic Hat", detail: "A simple hat for any Critter", category: "Simple", coinPrice: 10),
        StoreItem(id: "simple.ball", name: "Toy Ball", detail: "An extra ball", category: "Simple", coinPrice: 8),
        StoreItem(id: "simple.flower", name: "Flower Patch", detail: "Small flowers for the habitat", category: "Simple", coinPrice: 12),
        StoreItem(id: "simple.rock", name: "Smooth Rock", detail: "A decorative rock", category: "Simple", coinPrice: 6),
        StoreItem(id: "simple.critter", name: "Common Critter", detail: "One extra everyday Critter", category: "Simple", coinPrice: 25),
        // Specials — real money only
        StoreItem(id: "com.playdjgames.critterkingdoms.special.golden", name: "Golden Critter", detail: "Exclusive shiny Critter", category: "Special", coinPrice: nil),
        StoreItem(id: "com.playdjgames.critterkingdoms.special.castleplus", name: "Royal Castle Pack", detail: "Extra towers and flags", category: "Special", coinPrice: nil),
        StoreItem(id: "com.playdjgames.critterkingdoms.special.founder", name: "Founder Bundle", detail: "Golden Critter + Royal Castle + 200 coins", category: "Special", coinPrice: nil),
        // Coin packages — real money only
        StoreItem(id: "com.playdjgames.critterkingdoms.coins.small", name: "Small Coin Pouch", detail: "50 coins", category: "Coins", coinPrice: nil),
        StoreItem(id: "com.playdjgames.critterkingdoms.coins.bag", name: "Coin Bag", detail: "120 coins", category: "Coins", coinPrice: nil),
        StoreItem(id: "com.playdjgames.critterkingdoms.coins.chest", name: "Coin Chest", detail: "350 coins", category: "Coins", coinPrice: nil)
    ]
}
