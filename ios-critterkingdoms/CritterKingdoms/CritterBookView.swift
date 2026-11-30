import SwiftUI

struct CritterBookView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        List {
            Section {
                ForEach(store.state.discovered) { c in
                    CritterRow(critter: c)
                        .listRowBackground(Theme.surface)
                }
            } header: {
                Text("Discover, befriend, and grow your kingdom together.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .textCase(nil)
                    .padding(.bottom, 4)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.cream.ignoresSafeArea())
        .navigationTitle("My Critters")
    }
}

private struct CritterRow: View {
    @Environment(GameStore.self) private var store
    let critter: Critter

    var body: some View {
        HStack(spacing: 14) {
            Image(Theme.imageName(forSpecies: critter.species))
                .resizable()
                .scaledToFit()
                .padding(6)
                .frame(width: 64, height: 64)
                .background(Theme.meadowLight.opacity(0.6), in: .rect(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(critter.name)
                        .font(.headline)
                        .fontDesign(.rounded)
                        .foregroundStyle(Theme.ink)
                    if critter.isStarter {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(Theme.sun)
                    }
                }
                Text(critter.species)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    FriendshipBar(value: critter.friendship)
                    Text("\(critter.friendship) / 5")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                if !store.unlocks(for: critter.id).isEmpty {
                    Text(store.unlocks(for: critter.id).joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Button("Change Outfit") {
                    let options = ["none", "hat", "pirate", "space"]
                    let current = critter.outfit ?? "none"
                    let nextIndex = ((options.firstIndex(of: current) ?? 0) + 1) % options.count
                    let next = options[nextIndex]
                    if let i = store.state.discovered.firstIndex(where: { $0.id == critter.id }) {
                        store.state.discovered[i].outfit = next == "none" ? nil : next
                        // Keep the separate starter copy in sync so the Meadow sees the outfit.
                        if store.state.starter?.id == critter.id {
                            store.state.starter?.outfit = next == "none" ? nil : next
                        }
                        // Force the starter copy to be identical to the discovered entry.
                        store.state.starter = store.state.discovered.first(where: { $0.isStarter })
                        store.save()
                    }
                }
                .font(.caption)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityValue("Friendship \(critter.friendship) of 5")
    }
}

struct FriendshipBar: View {
    let value: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { i in
                Capsule()
                    .fill(i < value ? Theme.leaf : Color.black.opacity(0.08))
                    .frame(height: 10)
            }
        }
        .frame(maxWidth: 160)
        .animation(.spring, value: value)
    }
}
