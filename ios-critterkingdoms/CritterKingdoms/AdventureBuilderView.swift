import SwiftUI
import Combine

struct AdventurePiece: Identifiable, Codable {
    let id: UUID
    var kind: String
    var x: Double
    var y: Double
}

struct AdventureBuilderView: View {
    @Environment(GameStore.self) private var store
    @State private var pieces: [AdventurePiece] = []
    @State private var selected = "tree"
    @State private var playing = false
    @State private var player = CGPoint(x: 60, y: 200)
    private let ticker = Timer.publish(every: 1/30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack {
            if !playing {
                HStack {
                    Button("Tree") { selected = "tree" }
                    Button("Rock") { selected = "rock" }
                    Button("Coin") { selected = "coin" }
                    Button("Clear") { pieces.removeAll(); saveAdventure() }
                    Button("Play") { playing = true; player = CGPoint(x: 60, y: 200) }
                }
                .padding()
            } else {
                Button("Stop") { playing = false }.padding()
            }
            ZStack {
                Color.green.opacity(0.3)
                ForEach(pieces) { p in
                    Circle().fill(p.kind == "coin" ? Color.yellow : p.kind == "rock" ? Color.gray : Color.green)
                        .frame(width: 24)
                        .position(x: p.x, y: p.y)
                }
                if playing {
                    Circle().fill(Color.yellow).frame(width: 28).position(player)
                }
            }
            .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                if !playing {
                    pieces.append(AdventurePiece(id: UUID(), kind: selected, x: v.location.x, y: v.location.y))
                    saveAdventure()
                }
            })
            .onReceive(ticker) { _ in
                guard playing else { return }
                // simple auto-move right for demo
                player.x += 2
                if player.x > 350 { playing = false }
            }
        }
        .navigationTitle("Adventure Builder")
        .onAppear { loadAdventure() }
    }

    private func saveAdventure() {
        if let data = try? JSONEncoder().encode(pieces) {
            UserDefaults.standard.set(data, forKey: "adventurePieces")
        }
    }

    private func loadAdventure() {
        if let data = UserDefaults.standard.data(forKey: "adventurePieces"),
           let saved = try? JSONDecoder().decode([AdventurePiece].self, from: data) {
            pieces = saved
        }
    }
}
