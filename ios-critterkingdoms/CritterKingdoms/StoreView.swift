import SwiftUI

struct StoreView: View {
    @Environment(GameStore.self) private var store
    @State private var parentUnlocked = false
    @State private var owned: Set<String> = []
    @State private var notEnough: String?

    var body: some View {
        Group {
            if !parentUnlocked {
                ParentGateView(unlocked: $parentUnlocked)
            } else {
                Text("Parent purchases only. No pressure. Optional content.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                List {
                    ForEach(["Simple", "Special", "Coins"], id: \.self) { cat in
                        Section(cat) {
                            ForEach(StoreCatalog.items.filter { $0.category == cat }) { item in
                                row(item)
                            }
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

    @ViewBuilder
    private func row(_ item: StoreItem) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.name).font(.headline)
                Text(item.detail).font(.caption).foregroundStyle(.secondary)
                if notEnough == item.id {
                    Text("Not enough coins")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            Spacer()
            if owned.contains(item.id) {
                Text("Owned").foregroundStyle(.green)
            } else {
                actionArea(item)
            }
        }
    }

    @ViewBuilder
    private func actionArea(_ item: StoreItem) -> some View {
        if let cost = item.coinPrice {
            Button("\(cost) coins") {
                // Placeholder until real StoreKit products are added.
                // Real purchase will go here later.
                if store.spendCoins(cost) {
                    owned.insert(item.id)
                    notEnough = nil
                } else {
                    notEnough = item.id
                }
            }
            .buttonStyle(.bordered)
        } else {
            Text("Real money")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
