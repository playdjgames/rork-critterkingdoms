import SwiftUI
import StoreKit

struct StoreView: View {
    @Environment(GameStore.self) private var store
    @State private var manager = PurchaseManager.shared
    @State private var parentUnlocked = false
    @State private var owned: Set<String> = []
    @State private var purchaseToast: String?

    var body: some View {
        Group {
            if !parentUnlocked {
                ParentGateView(unlocked: $parentUnlocked)
            } else {
                Text("Use the coins you earned. Grown-ups can buy special packs.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .center)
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
                                            showGotIt()
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                    .frame(minHeight: 48)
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
        .overlay {
            if let purchaseToast {
                Text(purchaseToast)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Theme.meadowLight, in: .capsule)
                    .overlay(Capsule().stroke(Theme.leaf, lineWidth: 2))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: purchaseToast)
    }

    /// Short, happy confirmation after any successful purchase.
    private func showGotIt() {
        purchaseToast = "You got it!"
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            purchaseToast = nil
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
                            showGotIt()
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .frame(minHeight: 48)
            } else {
                Text("Unavailable")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
