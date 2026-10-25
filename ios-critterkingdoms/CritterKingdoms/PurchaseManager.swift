import Foundation
import StoreKit

/// StoreKit 2 purchases for Special items and Coin Packages.
@Observable
final class PurchaseManager {
    static let shared = PurchaseManager()

    /// Products loaded from the App Store, matched to catalog ids.
    var products: [Product] = []
    /// Non-consumable product ids the player owns (Specials).
    var purchased: Set<String> = []

    private var updatesTask: Task<Void, Never>?

    /// Catalog items that cost real money.
    private var productIDs: [String] {
        StoreCatalog.items.filter { $0.coinPrice == nil }.map(\.id)
    }

    init() {
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                await self?.handle(result)
            }
        }
        Task { await load() }
    }

    deinit { updatesTask?.cancel() }

    @MainActor
    func load() async {
        if let loaded = try? await Product.products(for: productIDs) {
            products = loaded
        }
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, t.revocationDate == nil {
                purchased.insert(t.productID)
            }
        }
    }

    /// Returns true only when the purchase went through and was verified.
    @MainActor
    @discardableResult
    func buy(_ id: String) async -> Bool {
        guard let product = products.first(where: { $0.id == id }),
              let result = try? await product.purchase() else { return false }
        switch result {
        case .success(let verification):
            guard case .verified(let t) = verification else { return false }
            if product.type == .nonConsumable { purchased.insert(t.productID) }
            await t.finish()
            return true
        default:
            return false // cancelled or pending (e.g. Ask to Buy)
        }
    }

    @MainActor
    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let t) = result else { return }
        if t.productType == .nonConsumable, t.revocationDate == nil {
            purchased.insert(t.productID)
        }
        await t.finish()
    }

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
