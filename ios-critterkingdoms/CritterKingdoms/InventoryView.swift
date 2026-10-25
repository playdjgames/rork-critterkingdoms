import SwiftUI

/// Minimal placeholder so the Home "Inventory" destination compiles.
/// Replace with the real inventory screen.
struct InventoryView: View {
    @State private var owned: Set<String> = []

    private var ownedItems: [StoreItem] {
        StoreCatalog.items.filter { owned.contains($0.id) }
    }

    var body: some View {
        List {
            ForEach(ownedItems) { item in
                HStack {
                    VStack(alignment: .leading) {
                        Text(item.name).font(.headline)
                        Text(item.detail).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(item.category).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .overlay {
            if ownedItems.isEmpty {
                ContentUnavailableView("Nothing here yet", systemImage: "shippingbox", description: Text("Buy things in the Shop and they'll show up here."))
            }
        }
        .navigationTitle("Inventory")
        .onAppear {
            if let data = UserDefaults.standard.data(forKey: "ownedItems"),
               let set = try? JSONDecoder().decode(Set<String>.self, from: data) {
                owned = set
            }
        }
    }
}
