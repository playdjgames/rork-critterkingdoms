import Foundation

/// Placeholder purchase manager. Real StoreKit wiring comes later;
/// coinsFor maps product ids to their coin rewards.
final class PurchaseManager {
    static let shared = PurchaseManager()

    func coinsFor(_ id: String) -> Int {
        switch id {
        case "com.playdjgames.critterkingdoms.coins.small": return 50
        case "com.playdjgames.critterkingdoms.coins.bag": return 120
        case "com.playdjgames.critterkingdoms.coins.chest": return 350
        case "com.playdjgames.critterkingdoms.special.founder": return 200
        default: return 0
        }
    }
}
