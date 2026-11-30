import SwiftUI
import Combine

struct ForestView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var playerPos = CGPoint(x: 180, y: 400)
    @State private var joy = CGSize.zero
    @State private var found: Set<String> = []
    @State private var alreadyCelebrated = UserDefaults.standard.bool(forKey: "forestCelebrated")
    @State private var toastName: String?
    @State private var toastScale: CGFloat = 0.5
    @State private var toastWork: DispatchWorkItem?
    private let ticker = Timer.publish(every: 1/60, on: .main, in: .common).autoconnect()

    private let critters: [(name: String, image: String, spot: CGPoint)] = [
        ("Moss", "leafy_bulb_critter_small", CGPoint(x: 0.3, y: 0.3)),
        ("Twig", "gray_rock_critter_sprout_small", CGPoint(x: 0.7, y: 0.45)),
        ("Fern", "water_droplet_critter_small", CGPoint(x: 0.5, y: 0.7))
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
                ForEach(critters, id: \.name) { c in
                    if !found.contains(c.name) {
                        forestCritter(c)
                            .position(x: size.width * c.spot.x, y: size.height * c.spot.y)
                            .onTapGesture { find(c) }
                    }
                }
                Circle().fill(Color.yellow).frame(width: 32).position(playerPos)
                // Joystick
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 120, height: 120)
                    Circle()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: 48, height: 48)
                        .offset(joy)
                }
                .gesture(DragGesture().onChanged { joy = CGSize(width: min(max($0.translation.width, -40), 40), height: min(max($0.translation.height, -40), 40)) }.onEnded { _ in joy = .zero })
                .contentShape(Circle())
                .position(x: 70, y: size.height - 80)
            }
            .onReceive(ticker) { _ in
                playerPos.x = min(max(20, playerPos.x + joy.width * 0.05), size.width - 20)
                playerPos.y = min(max(20, playerPos.y + joy.height * 0.05), size.height - 20)
            }
            .overlay(alignment: .top) {
                Text("Found \(found.count)/3")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(found.count == critters.count ? .green : Theme.ink)
                    .padding()
                    .background(.ultraThinMaterial, in: .capsule)
            }
            .overlay {
                if let toastName {
                    Text("You found \(toastName)!")
                        .font(.title.weight(.heavy))
                        .fontDesign(.rounded)
                        .foregroundStyle(Theme.ink)
                        .padding()
                        .background(Theme.cream, in: .capsule)
                        .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                        .scaleEffect(toastScale)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: toastScale)
                }
            }
            .overlay {
                if found.count == critters.count && !alreadyCelebrated {
                    VStack(spacing: 20) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(Theme.sun)
                            .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                        Text("Forest friends found!")
                            .font(.title.weight(.heavy))
                            .fontDesign(.rounded)
                            .foregroundStyle(Theme.ink)
                        HStack(spacing: 12) {
                            Button("Back to Meadow") {
                                UserDefaults.standard.set(true, forKey: "forestCelebrated")
                                alreadyCelebrated = true
                                dismiss()
                            }
                                .buttonStyle(.borderedProminent)
                            Button("Don't show again") {
                                UserDefaults.standard.set(true, forKey: "forestCelebrated")
                                alreadyCelebrated = true
                                dismiss()
                            }
                                .buttonStyle(.bordered)
                        }
                    }
                    .padding(28)
                    .background(Theme.cream, in: .rect(cornerRadius: 24))
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                    .transition(.scale(scale: 0.5).combined(with: .opacity))
                }
            }
            .overlay(alignment: .bottom) {
                if found.isEmpty {
                    Text("Drag the circle to move. Tap the critters!")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding()
                        .background(.ultraThinMaterial, in: .capsule)
                        .padding(.bottom, 24)
                }
            }
        }
        .navigationTitle("Forest")
        .onAppear {
            loadFound()
            if found.count == critters.count {
                alreadyCelebrated = UserDefaults.standard.bool(forKey: "forestCelebrated")
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: found)
    }

    /// One of the three hidden critters: a real picture bouncing gently over a soft shadow.
    private func forestCritter(_ c: (name: String, image: String, spot: CGPoint)) -> some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Image(c.image)
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .background(alignment: .bottom) {
                    Ellipse().fill(.black.opacity(0.15)).frame(width: 40, height: 10).offset(y: 4)
                }
                .offset(y: sin(t * 2.2) * 3)
        }
        .contentShape(Rectangle())
        .accessibilityLabel("Hidden critter \(c.name)")
        .accessibilityAddTraits(.isButton)
    }

    private func loadFound() {
        if let data = UserDefaults.standard.data(forKey: "forestFound"),
           let set = try? JSONDecoder().decode(Set<String>.self, from: data) {
            found = set
        }
    }

    private func saveFound() {
        if let data = try? JSONEncoder().encode(found) {
            UserDefaults.standard.set(data, forKey: "forestFound")
        }
    }

    /// Tapping an unfound critter: sound, discover, coins, quest progress, big toast, hide.
    private func find(_ c: (name: String, image: String, spot: CGPoint)) {
        guard !found.contains(c.name) else { return }
        AudioManager.shared.playSFX("yum")
        let isNew = !store.state.discovered.contains(where: { $0.name == c.name })
        if isNew {
            let critter = Critter(id: UUID(), name: c.name, species: "Forest Critter", friendship: 0, isStarter: false, outfit: nil)
            store.state.discovered.append(critter)
            store.addCoins(15)
            store.save()
            store.progressQuest("find")
        }
        found.insert(c.name)
        saveFound()
        // Third find: top the quest up, but only if it isn't already complete.
        if found.count == critters.count && !store.celebrateQuest("find") {
            store.progressQuest("find")
        }
        // Large center toast, scaling up from 0.5, for 2 seconds.
        toastWork?.cancel()
        toastName = c.name
        toastScale = 0.5
        DispatchQueue.main.async {
            toastScale = 1.0
        }
        let work = DispatchWorkItem { toastName = nil }
        toastWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: work)
    }
}
