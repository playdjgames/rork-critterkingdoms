import SwiftUI
import StoreKit

struct StoreView: View {
    @Environment(GameStore.self) private var store
    @State private var manager = PurchaseManager.shared
    @State private var parentUnlocked = false
    @State private var owned: Set<String> = []

    var body: some View {
        Group {
            if !parentUnlocked {
                ParentGateView(unlocked: $parentUnlocked)
            } else {
                Text("Simple items use coins you earn. Specials and coin packs use real money.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                List {
                    Section("Simple — use coins") {
                        ForEach(StoreCatalog.items.filter { $0.category == "Simple" }) { item in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(item.name).font(.headline)
                                    Text(item.detail).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if owned.contains(item.id) {
                                    Text("Owned").foregroundStyle(.green)
                                } else {
                                    Button("\(item.coinPrice ?? 0) coins") {
                                        if store.spendCoins(item.coinPrice ?? 0) {
                                            owned.insert(item.id)
                                            // Make the purchase stick at once: save the game state too.
                                            store.save()
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                    .disabled(store.state.coins < (item.coinPrice ?? 0))
                                }
                            }
                        }
                    }
                    Text("Specials and coin packs appear after products are created in App Store Connect.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Section("Special — real money") {
                        ForEach(StoreCatalog.items.filter { $0.category == "Special" }) { item in
                            realMoneyRow(item)
                        }
                    }
                    Section("Coin Packages — real money") {
                        ForEach(StoreCatalog.items.filter { $0.category == "Coins" }) { item in
                            realMoneyRow(item)
                        }
                    }
                }
                .navigationTitle("Shop")
            }
        }
        .onAppear {
            if let data = UserDefaults.standard.data(forKey: "ownedItems"),
               let set = try? JSONDecoder().decode(Set<String>.self, from: data) {
                owned = set
            }
        }
        .onChange(of: owned) { _, new in
            if let data = try? JSONEncoder().encode(new) {
                UserDefaults.standard.set(data, forKey: "ownedItems")
            }
        }
    }

    private func realMoneyRow(_ item: StoreItem) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.name).font(.headline)
                Text(item.detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if manager.purchased.contains(item.id) {
                Text("Owned").foregroundStyle(.green)
            } else if let product = manager.products.first(where: { $0.id == item.id }) {
                Button(product.displayPrice) {
                    Task {
                        // Only grant coins when the purchase actually succeeds (not on cancel).
                        if await manager.buy(item.id) {
                            let amount = manager.coinsFor(item.id)
                            if amount > 0 { store.addCoins(amount) }
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
            } else {
                Text("Unavailable")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
