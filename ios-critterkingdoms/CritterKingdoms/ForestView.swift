import SwiftUI
import Combine

struct ForestView: View {
    @Environment(GameStore.self) private var store
    @State private var playerPos = CGPoint(x: 180, y: 400)
    @State private var joy = CGSize.zero
    @State private var found: Set<String> = []
    private let ticker = Timer.publish(every: 1/60, on: .main, in: .common).autoconnect()

    private let critters = [
        ("Moss", CGPoint(x: 0.3, y: 0.3)),
        ("Twig", CGPoint(x: 0.7, y: 0.45)),
        ("Fern", CGPoint(x: 0.5, y: 0.7))
    ]

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                LinearGradient(colors: [Color(hex: 0x1B5E20), Color(hex: 0x2E7D32)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                ForEach(0..<8, id: \.self) { i in
                    Circle().fill(Color(hex: 0x1B5E20)).frame(width: 70)
                        .position(x: size.width * (0.1 + CGFloat(i % 4) * 0.25), y: size.height * (i < 4 ? 0.2 : 0.6))
                }
                ForEach(critters, id: \.0) { name, spot in
                    if !found.contains(name) {
                        Circle().fill(Color.green).frame(width: 28)
                            .position(x: size.width * spot.x, y: size.height * spot.y)
                            .onTapGesture {
                                found.insert(name)
                                let c = Critter(id: UUID(), name: name, species: "Forest Critter", friendship: 0, isStarter: false, outfit: nil)
                                if !store.state.discovered.contains(where: { $0.name == name }) {
                                    store.state.discovered.append(c)
                                    store.addCoins(15)
                                    store.save()
                                }
                            }
                    }
                }
                Circle().fill(Color.yellow).frame(width: 32).position(playerPos)
                Circle().fill(Color.white.opacity(0.3)).frame(width: 90)
                    .gesture(DragGesture().onChanged { joy = CGSize(width: min(max($0.translation.width, -40), 40), height: min(max($0.translation.height, -40), 40)) }.onEnded { _ in joy = .zero })
                    .position(x: 70, y: size.height - 80)
            }
            .onReceive(ticker) { _ in
                playerPos.x = min(max(20, playerPos.x + joy.width * 0.05), size.width - 20)
                playerPos.y = min(max(20, playerPos.y + joy.height * 0.05), size.height - 20)
            }
        }
        .navigationTitle("Forest")
        .overlay(alignment: .top) {
            Text("Found \(found.count)/3").padding().background(.ultraThinMaterial)
        }
    }
}
