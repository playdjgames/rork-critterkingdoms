import SwiftUI

struct HabitatView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        ZStack {
            Theme.meadow.ignoresSafeArea()
            VStack {
                Text("Your Critter's Home")
                    .font(.title2.bold())
                Text("Place items here. Critters rest when you leave the meadow.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Habitat")
    }
}
