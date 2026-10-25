import SwiftUI

struct StoreView: View {
    @Environment(GameStore.self) private var store
    @State private var parentUnlocked = false
    @State private var owned: Set<String> = []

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
                    ForEach(["Critters", "Outfits", "Decor", "Habitats", "Vehicles", "Worlds"], id: \.self) { cat in
                        Section(cat) {
                            ForEach(StoreCatalog.items.filter { $0.category == cat }) { item in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(item.name).font(.headline)
                                        Text(item.detail).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if owned.contains(item.id) {
                                        Text("Owned").foregroundStyle(.green)
                                    } else {
                                        Button(item.price) {
                                            // Placeholder until real StoreKit products are added.
                                            // Real purchase will go here later.
                                            owned.insert(item.id)
                                        }
                                        .buttonStyle(.bordered)
                                    }
                                }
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
}
