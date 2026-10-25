import SwiftUI

struct HabitatView: View {
    @Environment(GameStore.self) private var store
    @State private var selected = ItemKind.tree

    var body: some View {
        VStack {
            HStack {
                Button("Tree") { selected = ItemKind.tree }
                Button("Rock") { selected = ItemKind.rock }
                Button("Toy") { selected = ItemKind.toy }
                Button("Undo") { store.undo() }
            }
            .padding()
            ZStack {
                Theme.meadow.ignoresSafeArea()
                ForEach(store.state.placed) { item in
                    PlacedItemIcon(kind: item.kind)
                        .position(x: item.x, y: item.y)
                }
            }
            .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                store.place(kind: selected, x: v.location.x, y: v.location.y)
            })
        }
        .navigationTitle("Habitat")
    }
}
