import SwiftUI

struct InventoryView: View {
    @State private var owned: Set<String> = []

    private var ownedItems: [StoreItem] {
        StoreCatalog.items.filter { owned.contains($0.id) }
    }

    var body: some View {
        List {
            ForEach(ownedItems) { item in
                HStack(spacing: 14) {
                    itemIcon(item)
                        .frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name).font(.headline)
                        Text(item.detail).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("You own this")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                }
                .padding(.vertical, 4)
            }
        }
        .overlay {
            if ownedItems.isEmpty {
                ContentUnavailableView {
                    Label("Nothing here yet", systemImage: "shippingbox")
                } description: {
                    Text("Your items will show up here after you buy them in the Shop.")
                }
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

    /// A picture that matches the item, so kids recognise what they own.
    @ViewBuilder
    private func itemIcon(_ item: StoreItem) -> some View {
        switch item.id {
        case "simple.hat":
            Image(systemName: "crown.fill").font(.title).foregroundStyle(.yellow)
        case "simple.ball":
            Image(systemName: "circle.fill").font(.title).foregroundStyle(.blue)
        case "simple.flower":
            Image(systemName: "flower.fill").font(.title).foregroundStyle(.pink)
        case "simple.rock":
            Image(systemName: "diamond.fill").font(.title).foregroundStyle(.gray)
        case "simple.critter":
            Image("gray_rock_critter_sprout_small").resizable().scaledToFit()
        default:
            Image(systemName: "gift.fill").font(.title).foregroundStyle(Theme.leaf)
        }
    }
}
