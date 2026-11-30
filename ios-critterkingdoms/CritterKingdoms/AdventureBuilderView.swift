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
    @State private var joy: CGSize = .zero
    @State private var bumpUntil: Date? = nil
    @State private var adventureWon = false
    @State private var toast: String? = nil
    @State private var toastTask: Task<Void, Never>? = nil
    @State private var canvasSize: CGSize = .zero
    private let ticker = Timer.publish(every: 1/30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack {
            if !playing {
                HStack {
                    Button("Tree") { selected = "tree" }
                    Button("Rock") { selected = "rock" }
                    Button("Coin") { selected = "coin" }
                    Button("Clear") { pieces.removeAll(); saveAdventure() }
                    Button("Play") {
                        playing = true
                        adventureWon = false
                        player = CGPoint(x: min(max(30, 60), canvasSize.width - 30), y: min(max(30, 200), canvasSize.height - 30))
                    }
                }
                .padding()
            } else {
                Button("Stop") { playing = false }.padding()
            }
            GeometryReader { geo in
                let size = geo.size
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
                .overlay(alignment: .bottomLeading) {
                    if playing {
                        miniJoystick.padding(16)
                    }
                }
                .overlay(alignment: .top) {
                    if let toast {
                        Text(toast)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Theme.meadowLight, in: .capsule)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .overlay {
                    if adventureWon {
                        ZStack {
                            Color.black.opacity(0.35).ignoresSafeArea()
                            VStack(spacing: 18) {
                                Text("Adventure complete!")
                                    .font(.title.bold())
                                    .foregroundStyle(Theme.ink)
                                finishBackButton
                            }
                            .padding(28)
                            .background(Theme.cream, in: RoundedRectangle(cornerRadius: 20))
                        }
                        .transition(.opacity)
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: toast)
                .animation(.easeInOut(duration: 0.2), value: adventureWon)
                .onChange(of: size) { _, new in
                    canvasSize = new
                }
                .onAppear { canvasSize = size }
                .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                    if !playing {
                        let clampedX = min(max(20, v.location.x), size.width - 20)
                        let clampedY = min(max(20, v.location.y), size.height - 20)
                        pieces.append(AdventurePiece(id: UUID(), kind: selected, x: clampedX, y: clampedY))
                        saveAdventure()
                    }
                })
                .onReceive(ticker) { _ in
                    guard playing, !adventureWon else { return }
                    tick(size: size)
                }
            }
        }
        .navigationTitle("Adventure Builder")
        .onAppear { loadAdventure() }
    }

    /// Small play joystick in the bottom-left, same style as the Meadow's, 90 points wide.
    private var miniJoystick: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.7))
                .frame(width: 90, height: 90)
                .shadow(color: .black.opacity(0.12), radius: 4)
            Circle()
                .fill(Color.white.opacity(0.95))
                .frame(width: 34, height: 34)
                .offset(joy)
                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { v in
                    let limit: CGFloat = 25
                    joy = CGSize(
                        width: min(max(v.translation.width, -limit), limit),
                        height: min(max(v.translation.height, -limit), limit)
                    )
                }
                .onEnded { _ in
                    withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.7)) {
                        joy = .zero
                    }
                }
        )
        .accessibilityLabel("Movement control")
    }

    /// Big green Back button for the win overlay.
    private var finishBackButton: some View {
        Button("Back") {
            adventureWon = false
            playing = false
            player = CGPoint(x: 60, y: 200)
        }
        .buttonStyle(BigKidButtonStyle())
        .frame(maxWidth: 220)
    }

    // MARK: - Play tick

    private func tick(size: CGSize) {
        // Collect coins first, so a bump never blocks a pickup.
        for p in pieces where p.kind == "coin" && hypot(p.x - player.x, p.y - player.y) < 20 {
            pieces.removeAll { $0.id == p.id }
            saveAdventure()
            store.addCoins(5)
            showToast("Got a coin!")
        }
        // Bumped into a tree or rock: no movement for 0.3 seconds.
        if let until = bumpUntil {
            if Date() < until { return }
            bumpUntil = nil
        }
        for p in pieces where p.kind != "coin" && hypot(p.x - player.x, p.y - player.y) < 20 {
            bumpUntil = Date().addingTimeInterval(0.3)
            showToast("Bump!")
            return
        }
        // Move with the joystick, clamped inside the green area.
        let speed: CGFloat = 0.06
        player.x = min(max(14, player.x + joy.width * speed), size.width - 14)
        player.y = min(max(14, player.y + joy.height * speed), size.height - 14)
        // Win: reach the right edge.
        if player.x > size.width - 40 {
            playing = false
            adventureWon = true
        }
    }

    private func showToast(_ message: String) {
        toast = message
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            toast = nil
        }
    }

    // MARK: - Save / load (unchanged)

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
