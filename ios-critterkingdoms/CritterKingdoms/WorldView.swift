import SwiftUI
import Combine

struct WorldView: View {
    @Environment(GameStore.self) private var store
    @State private var playerPos: CGPoint?
    @State private var joy = CGSize.zero
    @State private var facingLeft = false
    @State private var nearby: Set<String> = []
    @State private var toast: String?
    @State private var toastID = 0
    @State private var reactionTick = 0
    @State private var isWalking = false
    @State private var isSleeping = false
    @State private var isPlaying = false
    @State private var cameraOffset = CGSize.zero
    @State private var followerPos = CGPoint(x: 160, y: 280)
    @State private var burst = false
    @State private var raceActive = false
    @State private var raceTime = 0.0
    @State private var ignoreWildUntil: Date? = nil
    @State private var ownedSimple: Set<String> = []
    @State private var inForest = false
    @State private var onBoat = false
    @State private var boatX: CGFloat = 0
    @State private var boatY: CGFloat = 0
    @State private var critterTarget = CGPoint(x: 200, y: 300)
    // Interaction feedback
    @State private var feedScale: CGFloat = 1.0
    @State private var bounceY: CGFloat = 0
    @State private var crumbsActive = false
    @State private var crumbsRise = false
    @State private var crumbsTick = 0
    @State private var zzzActive = false
    @State private var zzzRise = false
    @State private var zzzTick = 0
    @State private var shownBestFriends = UserDefaults.standard.bool(forKey: "shownBestFriends")
    @State private var petPos = CGPoint(x: 240, y: 360)
    @State private var showItems = false
    // Frame counters live in a plain class so ticking them doesn't redraw the whole world 60 times a second.
    @State private var counters = TickCounters()

    private let ticker = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    private let joyRadius: CGFloat = 44

    // Prop anchors as fractions of the world size.
    private let bedSpot = CGPoint(x: 0.22, y: 0.26)
    private let foodSpot = CGPoint(x: 0.24, y: 0.40)
    private let ballSpot = CGPoint(x: 0.40, y: 0.33)
    private var wildSpot: CGPoint {
        inForest ? CGPoint(x: 0.3, y: 0.4) : CGPoint(x: 0.64, y: 0.40)
    }
    private let secondWildSpot = CGPoint(x: 0.8, y: 0.65)
    private let extraBallSpot = CGPoint(x: 0.55, y: 0.42)

    private let coinSpots = [CGPoint(x: 0.3, y: 0.55), CGPoint(x: 0.7, y: 0.3), CGPoint(x: 0.5, y: 0.75)]
    @State private var collected: Set<Int> = []

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
            Group {
                // Ground with subtle texture
                LinearGradient(colors: inForest ? [Color(hex: 0x2E7D32), Color(hex: 0x1B5E20)] : [Color(hex: 0x6B9B37), Color(hex: 0x4A7C23)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                // Soft grass speckles (seeded per index so they stay put between frames)
                ForEach(0..<40, id: \.self) { i in
                    var rng = SeededRandom(seed: UInt64(i + 1) &* 2654435761)
                    let d = 2 + rng.next() * 3
                    let x = rng.next() * size.width
                    let y = rng.next() * size.height
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: d)
                        .position(x: x, y: y)
                }
                .allowsHitTesting(false)
                if !inForest {
                // River with gradient and edge highlight
                Path { p in
                    p.move(to: CGPoint(x: size.width * 0.72, y: 0))
                    p.addCurve(to: CGPoint(x: size.width * 0.68, y: size.height),
                               control1: CGPoint(x: size.width * 0.78, y: size.height * 0.3),
                               control2: CGPoint(x: size.width * 0.62, y: size.height * 0.7))
                }
                .stroke(LinearGradient(colors: [Color(hex: 0x4A90A4), Color(hex: 0x2E6B7A)], startPoint: .top, endPoint: .bottom), lineWidth: 36)
                .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                .allowsHitTesting(false)
                // Trees with trunks and layered canopy
                ForEach([(0.15, 0.18), (0.48, 0.14), (0.12, 0.58), (0.42, 0.72), (0.88, 0.52)], id: \.0) { spot in
                    VStack(spacing: 0) {
                        ZStack {
                            Circle().fill(Color(hex: 0x3D6B1E)).frame(width: 64, height: 50).offset(y: 6)
                            Circle().fill(Color(hex: 0x5A8F2A)).frame(width: 58, height: 48)
                            Circle().fill(Color(hex: 0x7CB342).opacity(0.4)).frame(width: 20, height: 14).offset(x: -8, y: -10)
                        }
                        Rectangle().fill(Theme.trunk).frame(width: 8, height: 14)
                    }
                    .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                    .position(x: size.width * spot.0, y: size.height * spot.1)
                }
                .allowsHitTesting(false)
                // Objects with soft shadows and big touch targets for small fingers
                bed.shadow(color: .black.opacity(0.18), radius: 3, y: 2)
                    .frame(width: 70, height: 70).contentShape(Rectangle())
                    .position(point(bedSpot, size))
                foodBowl.shadow(color: .black.opacity(0.18), radius: 3, y: 2)
                    .frame(width: 70, height: 70).contentShape(Rectangle())
                    .position(point(foodSpot, size))
                ball.shadow(color: .black.opacity(0.18), radius: 3, y: 2)
                    .frame(width: 70, height: 70).contentShape(Rectangle())
                    .position(point(ballSpot, size))
                // Wild critter and player keep their existing TimelineView animations
                wildCritter.position(point(wildSpot, size)).onTapGesture { discover() }
                // Race finish line: visible only while a race is running.
                if raceActive {
                    Rectangle().fill(Theme.sun)
                        .frame(width: 8, height: 80)
                        .position(point(wildSpot, size))
                        .allowsHitTesting(false)
                        .accessibilityLabel("Race finish line")
                }
                // Floating action labels: visible only while the player is within 70 points
                actionLabel("Nap", spot: point(bedSpot, size), p: playerPos)
                actionLabel("Feed", spot: point(foodSpot, size), p: playerPos)
                actionLabel("Play", spot: point(ballSpot, size), p: playerPos)
                } else {
                    // darker ground already handled
                    ForEach(0..<6, id: \.self) { i in
                        tree(size: 80).position(x: size.width * (0.15 + CGFloat(i) * 0.14), y: size.height * (i % 2 == 0 ? 0.25 : 0.55))
                    }
                    Circle().fill(Color.brown).frame(width: 40).position(x: size.width * 0.5, y: size.height * 0.7) // log
                    Circle().fill(Color.green).frame(width: 22).position(x: size.width * 0.3, y: size.height * 0.4) // Pip spot
                }
                ForEach(coinSpots.indices, id: \.self) { i in
                    if !collected.contains(i) {
                        Circle().fill(Color.yellow).frame(width: 18)
                            .position(point(coinSpots[i], size))
                            .onTapGesture {
                                collected.insert(i)
                                store.addCoins(1)
                                show("Found a coin!")
                            }
                    }
                }
                // Items placed in Build mode
                ForEach(store.state.placed) { item in
                    PlacedItemIcon(kind: item.kind)
                        .position(x: item.x, y: item.y)
                        .allowsHitTesting(false)
                }
                // Owned shop items appear in the meadow every load
                if ownedSimple.contains("simple.ball") {
                    Circle().fill(Color.blue).frame(width: 20)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                        .frame(width: 70, height: 70).contentShape(Rectangle())
                        .position(point(extraBallSpot, size))
                }
                if ownedSimple.contains("simple.flower") {
                    ZStack {
                        Circle().fill(Color.pink).frame(width: 12).offset(x: -8, y: -4)
                        Circle().fill(Color.pink).frame(width: 12).offset(x: 8, y: -2)
                        Circle().fill(Color.pink).frame(width: 12).offset(y: 6)
                    }
                    .position(x: size.width * 0.18, y: size.height * 0.28)
                    .allowsHitTesting(false)
                }
                if ownedSimple.contains("simple.rock") {
                    RoundedRectangle(cornerRadius: 4).fill(Color.gray).frame(width: 22, height: 14)
                        .position(x: size.width * 0.62, y: size.height * 0.58)
                }
                Circle().fill(Color.green).frame(width: 24)
                    .position(point(secondWildSpot, size))
                    .allowsHitTesting(false)
                if onBoat {
                    RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x5D4037)).frame(width: 60, height: 22)
                        .position(x: boatX, y: boatY + 14)
                }
                ZStack {
                    player
                        .scaleEffect(feedScale)
                        .offset(y: bounceY)
                        .opacity(isSleeping ? 0.6 : 1)
                    if crumbsActive {
                        feedCrumbs
                            .offset(y: -20)
                    }
                    if zzzActive {
                        zzzView
                    }
                }
                .position(playerPos ?? CGPoint(x: size.width * 0.38, y: size.height * 0.5))
                if ownedSimple.contains("simple.critter") {
                    Image("gray_rock_critter_sprout_small")
                        .resizable().scaledToFit().frame(width: 44, height: 44)
                        .position(petPos)
                }
                Circle().fill(Color.orange).frame(width: 28).position(followerPos)
            }
            .scaleEffect(1.6, anchor: .center)
            .offset(cameraOffset)
            if burst {
                ForEach(0..<8, id: \.self) { i in
                    Circle().fill(Color.yellow).frame(width: 6)
                        .offset(x: cos(Double(i) * .pi / 4) * 30, y: sin(Double(i) * .pi / 4) * 30)
                        .opacity(burst ? 0 : 1)
                        .animation(.easeOut(duration: 0.6), value: burst)
                }
                .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { burst = false } }
            }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 12) {
                    joystick
                    if let toast {
                        toastView(toast)
                            .id(toastID)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                    }
                }
                .padding(.leading, 20)
                .padding(.bottom, 12)
            }
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 12) {
                    Button(raceActive ? "Racing..." : "Race") {
                        raceActive = true
                        raceTime = 0
                        show("Race to Pebble!")
                    }
                    .disabled(raceActive)
                    Button {
                        loadOwned() // fresh read so a purchase in the Shop shows up right away
                        showItems = true
                    } label: {
                        Label("Items", systemImage: "bag.fill")
                    }
                }
                .padding()
            }
            .sheet(isPresented: $showItems) {
                NavigationStack {
                    List {
                        let ownedItems = StoreCatalog.items.filter { ownedSimple.contains($0.id) }
                        if ownedItems.isEmpty {
                            Label("No items yet — visit the Shop!", systemImage: "cart")
                        } else {
                            ForEach(ownedItems) { item in
                                Label(item.name, systemImage: "gift.fill")
                            }
                        }
                    }
                    .navigationTitle("Your Items")
                    .navigationBarTitleDisplayMode(.inline)
                }
                .presentationDetents([.medium])
            }
            .overlay(alignment: .top) {
                Button(inForest ? "Back to Meadow" : "Enter Forest") {
                    if !inForest { store.progressQuest("explore") }
                    inForest.toggle()
                }
                    .padding()
            }
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Button(onBoat ? "Leave Boat" : "Ride Boat") {
                        onBoat.toggle()
                        if onBoat {
                            boatX = playerPos?.x ?? 200
                            boatY = playerPos?.y ?? 300
                        }
                    }
                        .padding()
                }
                .padding(.top, 44)
            }
            .onAppear {
                loadOwned()
                if playerPos == nil {
                    playerPos = CGPoint(x: size.width * 0.38, y: size.height * 0.5)
                }
                if store.state.musicOn {
                    AudioManager.shared.playMusic()
                }
            }
            .onReceive(ticker) { _ in
                if raceActive { raceTime += 1.0/60.0 }
                // Idle nap: standing still for more than 2 seconds puts the critter to sleep until the player moves.
                guard size.width > 100, size.height > 100 else { return }
                if joy == .zero {
                    counters.idleTime += 1.0/60.0
                    if counters.idleTime > 2 && !isSleeping {
                        isSleeping = true
                        isPlaying = false
                    }
                } else {
                    if counters.idleTime > 2 { isSleeping = false }
                    counters.idleTime = 0
                }
                move(in: size)
                updatePet()
                let walking = joy != .zero
                if isWalking != walking { isWalking = walking }
                // Follower wanders to random spots only while the player isn't leading it.
                guard joy == .zero else { counters.critterIdle = 0; return }
                counters.critterIdle += 1
                if counters.critterIdle > 180 {
                    critterTarget = CGPoint(x: CGFloat.random(in: 40...(size.width - 40)), y: CGFloat.random(in: 40...(size.height - 40)))
                    counters.critterIdle = 0
                }
                let cdx = critterTarget.x - followerPos.x
                let cdy = critterTarget.y - followerPos.y
                if hypot(cdx, cdy) > 8 {
                    followerPos.x += cdx * 0.02
                    followerPos.y += cdy * 0.02
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationTitle("Meadow")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .sensoryFeedback(.success, trigger: reactionTick)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: toastID)
    }

    // MARK: - Movement

    private func move(in size: CGSize) {
        guard joy != .zero, var p = playerPos else { return }
        if onBoat {
            boatX = min(max(size.width * 0.62, boatX + joy.width * 0.04), size.width * 0.82)
            boatY = min(max(40, boatY + joy.height * 0.04), size.height - 40)
            playerPos = CGPoint(x: boatX, y: boatY)
            p = CGPoint(x: boatX, y: boatY)
        } else {
            let speed: CGFloat = 0.045
            p.x = min(max(24, p.x + joy.width * speed), size.width - 24)
            p.y = min(max(24, p.y + joy.height * speed), size.height - 24)
            p = CGPoint(x: p.x * 0.85 + (playerPos?.x ?? p.x) * 0.15, y: p.y * 0.85 + (playerPos?.y ?? p.y) * 0.15)
            playerPos = p
        }
        if joy.width < -2 { facingLeft = true } else if joy.width > 2 { facingLeft = false }
        // Zoomed camera: the world is scaled 1.6x around the screen center, so the offset is scaled too.
        let zoom: CGFloat = 1.6
        let target = CGSize(width: ((size.width / 2) - p.x) * zoom, height: ((size.height / 2) - p.y) * zoom)
        cameraOffset = CGSize(width: cameraOffset.width * 0.9 + target.width * 0.1, height: cameraOffset.height * 0.9 + target.height * 0.1)
        let dx = p.x - followerPos.x
        let dy = p.y - followerPos.y
        let dist = hypot(dx, dy)
        if dist > 40 {
            followerPos.x += dx * 0.08
            followerPos.y += dy * 0.08
        }
        let starterName = store.state.starter?.name ?? "Your critter"
        react("bed", near: point(bedSpot, size), radius: 40, at: p) {
            isSleeping = true
            isPlaying = false
            napZzz()
            show("\(starterName) curls up for a cozy nap")
        }
        react("food", near: point(foodSpot, size), radius: 40, at: p) {
            isSleeping = false
            isPlaying = false
            if let id = store.state.starter?.id {
                store.addFriendship(to: id)
            }
            store.progressQuest("feed")
            AudioManager.shared.playSFX("yum")
            celebrateFeed()
            show("Yum! \(starterName) is happy")
            checkBestFriends()
            if store.celebrateQuest("feed") { burst = true; show("You did it! +\(store.rewardAmount(for: "feed")) coins"); AudioManager.shared.playQuestComplete() }
        }
        react("ball", near: point(ballSpot, size), radius: 40, at: p) {
            isPlaying = true
            isSleeping = false
            if let id = store.state.starter?.id {
                store.addFriendship(to: id)
            }
            store.progressQuest("play")
            AudioManager.shared.playSFX("boing")
            bounceBall()
            show("Fun! \(starterName) loves playing")
            checkBestFriends()
            if store.celebrateQuest("play") { burst = true; show("You did it! +\(store.rewardAmount(for: "play")) coins"); AudioManager.shared.playQuestComplete() }
        }
        // The owned Toy Ball works exactly like the main one
        if ownedSimple.contains("simple.ball") {
            react("ball2", near: point(extraBallSpot, size), radius: 40, at: p) {
                isPlaying = true
                isSleeping = false
                if let id = store.state.starter?.id {
                    store.addFriendship(to: id)
                }
                store.progressQuest("play")
                AudioManager.shared.playSFX("boing")
                bounceBall()
                show("Fun! \(starterName) loves playing")
                checkBestFriends()
            }
        }
        if hypot(p.x - followerPos.x, p.y - followerPos.y) < 30 {
            // critter is close — small hop
            if !isPlaying { isPlaying = true }
        } else if !isSleeping && !nearby.contains("ball") {
            if isPlaying { isPlaying = false }
        }
        react("wild", near: point(wildSpot, size), radius: 50, at: p) {
            discover()
        }
        // Race finish: checked directly so it works even if already standing near the wild Critter.
        if raceActive && hypot(p.x - point(wildSpot, size).x, p.y - point(wildSpot, size).y) < 50 {
            raceActive = false
            // Ignore the wild discovery reaction for a moment so the finish toast isn't overwritten.
            nearby.insert("wild")
            ignoreWildUntil = Date().addingTimeInterval(1.5)
            if raceTime < 10 {
                store.addCoins(10)
                show("Finished in \(Int(raceTime)) seconds +10 coins")
            } else {
                show("Finished in \(Int(raceTime)) seconds")
            }
        }
        react("wild2", near: point(secondWildSpot, size), radius: 50, at: p) {
            store.discoverSecond()
            show("Found Pip!")
        }
        for item in store.state.placed where item.kind == ItemKind.toy {
            react("toy-\(item.id)", near: CGPoint(x: item.x, y: item.y), radius: 40, at: p) {
                if let id = store.state.starter?.id {
                    store.addFriendship(to: id)
                }
                show("Playing with the toy!")
            }
        }
    }

    /// Fires `action` once each time the player enters the radius.
    private func react(_ key: String, near target: CGPoint, radius: CGFloat, at p: CGPoint, action: () -> Void) {
        let inside = hypot(p.x - target.x, p.y - target.y) < radius
        if inside && !nearby.contains(key) {
            nearby.insert(key)
            CrashReporter.note("reaction start: \(key)")
            action()
            CrashReporter.note("reaction done: \(key) (screen redraw next)")
        } else if !inside && nearby.contains(key) {
            nearby.remove(key)
        }
    }

    private func discover() {
        if let until = ignoreWildUntil, Date() < until { return }
        let already = store.state.discovered.contains { $0.species == "Rock Critter" }
        store.discoverWild()
        store.progressQuest("find")
        show(already ? "Pebble is happy to see you!" : "Pebble joined your book!")
        if store.celebrateQuest("find") { burst = true; show("You did it! +\(store.rewardAmount(for: "find")) coins"); AudioManager.shared.playQuestComplete() }
    }

    // MARK: - Interaction feedback

    /// Floating "Feed" / "Play" / "Nap" tag shown 40 points above an object while the player is within 70 points.
    @ViewBuilder
    private func actionLabel(_ text: String, spot: CGPoint, p: CGPoint?) -> some View {
        let close = p.map { hypot($0.x - spot.x, $0.y - spot.y) < 70 } ?? false
        if close {
            Label(text, systemImage: "pawprint.fill")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.cream, in: Capsule())
                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
                .transition(.opacity)
                .position(x: spot.x, y: spot.y - 40)
        }
    }

    /// Food: puff up to 1.15 for 0.4s, then back, with three yellow crumbs floating up for 0.8s.
    private func celebrateFeed() {
        withAnimation(.easeInOut(duration: 0.2)) { feedScale = 1.15 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeInOut(duration: 0.2)) { feedScale = 1.0 }
        }
        crumbsActive = true
        crumbsRise = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { crumbsRise = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            crumbsActive = false
            crumbsRise = false
        }
    }

    /// Ball: two hops of 18 points, 0.15s up and 0.15s down each.
    private func bounceBall() {
        withAnimation(.easeOut(duration: 0.15)) { bounceY = -18 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeIn(duration: 0.15)) { bounceY = 0 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.15)) { bounceY = -18 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.easeIn(duration: 0.15)) { bounceY = 0 }
        }
    }

    /// Bed: a small "Zzz" drifting upward for 1.2 seconds.
    private func napZzz() {
        zzzTick += 1
        zzzActive = true
        zzzRise = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { zzzRise = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
            zzzActive = false
            zzzRise = false
        }
    }

    /// One-time celebration the first time friendship reaches 5.
    private func checkBestFriends() {
        guard (store.state.starter?.friendship ?? 0) == 5, !shownBestFriends else { return }
        UserDefaults.standard.set(true, forKey: "shownBestFriends")
        shownBestFriends = true
        show("Best friends forever!")
        AudioManager.shared.playQuestComplete()
    }

    private var feedCrumbs: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                Circle().fill(Theme.sun).frame(width: 8)
                    .offset(x: CGFloat(i - 1) * 12, y: crumbsRise ? -26 : 4)
                    .opacity(crumbsActive && !crumbsRise ? 1 : 0)
            }
        }
        .animation(.easeOut(duration: 0.8), value: crumbsRise)
    }

    private var zzzView: some View {
        Text("Zzz")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.ink)
            .offset(x: 18, y: zzzRise ? -34 : -6)
            .opacity(zzzActive && !zzzRise ? 1 : 0)
            .animation(.easeOut(duration: 1.2), value: zzzRise)
    }

    private func show(_ message: String) {
        toast = message
        toastID += 1
        reactionTick += 1
        let id = toastID
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            if toastID == id { toast = nil }
        }
    }

    private func point(_ f: CGPoint, _ size: CGSize) -> CGPoint {
        CGPoint(x: f.x * size.width, y: f.y * size.height)
    }

    private func loadOwned() {
        ownedSimple = store.state.ownedItemIDs
    }

    /// The owned Common Critter trails the player, a little slower, 30 points to the right.
    private func updatePet() {
        guard ownedSimple.contains("simple.critter"), let p = playerPos else { return }
        let target = CGPoint(x: p.x + 30, y: p.y)
        let dx = target.x - petPos.x
        let dy = target.y - petPos.y
        if hypot(dx, dy) > 6 {
            petPos.x += dx * 0.04
            petPos.y += dy * 0.04
        }
    }

    // MARK: - Pieces

    private var joystick: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 130, height: 130)
                .shadow(color: .black.opacity(0.12), radius: 4)
            Circle()
                .fill(Color.white.opacity(0.85))
                .frame(width: 48, height: 48)
                .offset(joy)
                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { v in
                    let limit: CGFloat = 36
                    let dx = min(max(v.translation.width, -limit), limit)
                    let dy = min(max(v.translation.height, -limit), limit)
                    withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.7)) {
                        joy = CGSize(width: dx, height: dy)
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        joy = .zero
                    }
                }
        )
        .contentShape(Circle())
        .accessibilityLabel("Joystick")
    }

    private func toastView(_ text: String) -> some View {
        Label(text, systemImage: "pawprint.fill")
            .font(.subheadline.weight(.semibold))
            .fontDesign(.rounded)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: .capsule)
            .background(Color.white.opacity(0.5), in: .capsule)
    }

    /// The player's own critter picture (Ember stays Ember in every pose).
    private var starterImage: String {
        Theme.imageName(forSpecies: store.state.starter?.species ?? "Dragon")
    }

    private var player: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                if isSleeping {
                    Image(starterImage).resizable().scaledToFit().frame(width: 48, height: 48)
                        .offset(y: sin(t * 2) * 1)
                } else if isPlaying {
                    Image(starterImage).resizable().scaledToFit().frame(width: 48, height: 48)
                        .rotationEffect(.degrees(sin(t * 6) * 12))
                        .offset(y: abs(sin(t * 8)) * -6)
                } else if isWalking {
                    Image(starterImage).resizable().scaledToFit().frame(width: 48, height: 48)
                        .scaleEffect(x: facingLeft ? -1 : 1, y: 1)
                        .offset(y: sin(t * 10) * 3)
                } else {
                    Image(starterImage).resizable().scaledToFit().frame(width: 48, height: 48)
                        .scaleEffect(x: facingLeft ? -1 : 1, y: 1)
                        .offset(y: sin(t * 1.5) * 1)
                }
                if (store.state.starter?.friendship ?? 0) >= 5 {
                    Circle().fill(Color.pink.opacity(0.6)).frame(width: 8).offset(y: 20)
                }
                if (store.state.starter?.friendship ?? 0) >= 3 {
                    Image(systemName: "sparkle").font(.caption2).offset(x: 16, y: -10)
                }
                if store.state.discovered.first(where: { $0.isStarter })?.outfit == "hat" {
                    Image(systemName: "crown.fill").foregroundStyle(.yellow).offset(y: -22)
                }
                if store.state.discovered.first(where: { $0.isStarter })?.outfit == "pirate" {
                    Image(systemName: "eye.fill").offset(y: -8)
                    Image(systemName: "flag.fill").font(.caption2).offset(x: 18, y: -16)
                }
                if store.state.discovered.first(where: { $0.isStarter })?.outfit == "space" {
                    Circle().stroke(Color.cyan, lineWidth: 2).frame(width: 36, height: 36)
                    Image(systemName: "sparkle").font(.caption2).offset(x: 14, y: -14)
                }
                // Owned Basic Hat: crown stays on in every pose
                if ownedSimple.contains("simple.hat") {
                    Image(systemName: "crown.fill").foregroundStyle(.yellow).offset(y: -22)
                }
            }
        }
    }

    private var wildCritter: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Image("gray_rock_critter_sprout_small")
                .resizable()
                .scaledToFit()
                .frame(width: 54, height: 54)
                .background(alignment: .bottom) {
                    Ellipse().fill(.black.opacity(0.15)).frame(width: 36, height: 9).offset(y: 3)
                }
                .overlay(alignment: .top) {
                    HStack(spacing: 6) {
                        Capsule().fill(Theme.sun).frame(width: 4, height: 10).rotationEffect(.degrees(-25))
                        Capsule().fill(Theme.sun).frame(width: 4, height: 12)
                        Capsule().fill(Theme.sun).frame(width: 4, height: 10).rotationEffect(.degrees(25))
                    }
                    .offset(y: -14)
                }
                .offset(y: sin(t * 2) * 2)
        }
            .contentShape(Rectangle())
            .accessibilityLabel("Wild critter Pebble")
            .accessibilityAddTraits(.isButton)
    }

    private var bed: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10).fill(Theme.bark).frame(width: 64, height: 46)
            RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0xF6D58E)).frame(width: 54, height: 36)
            RoundedRectangle(cornerRadius: 6).fill(.white).frame(width: 30, height: 12).offset(y: -9)
        }
        .shadow(color: .black.opacity(0.12), radius: 2, y: 3)
    }

    private var foodBowl: some View {
        ZStack {
            Ellipse().fill(Theme.berry).frame(width: 40, height: 26)
            Ellipse().fill(Color(hex: 0x7A4A22)).frame(width: 30, height: 14).offset(y: -3)
        }
        .shadow(color: .black.opacity(0.12), radius: 2, y: 3)
    }

    private var ball: some View {
        ZStack {
            Circle().fill(Theme.river)
            Rectangle().fill(.white).frame(width: 30, height: 7).rotationEffect(.degrees(-30))
        }
        .frame(width: 30, height: 30)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.15), radius: 2, y: 3)
    }

    private func tree(size: CGFloat) -> some View {
        ZStack {
            Ellipse().fill(.black.opacity(0.12)).frame(width: size * 0.9, height: size * 0.3).offset(y: size * 0.45)
            RoundedRectangle(cornerRadius: 4).fill(Theme.bark).frame(width: size * 0.18, height: size * 0.4).offset(y: size * 0.3)
            Circle().fill(Color(hex: 0x3E8E41)).frame(width: size * 0.8).offset(x: -size * 0.15, y: size * 0.02)
            Circle().fill(Color(hex: 0x3E8E41)).frame(width: size * 0.75).offset(x: size * 0.17, y: size * 0.04)
            Circle().fill(Theme.leaf).frame(width: size * 0.7).offset(y: -size * 0.14)
            Circle().fill(Color(hex: 0x6CC070)).frame(width: size * 0.25).offset(x: -size * 0.1, y: -size * 0.24)
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
    }

    private func river(_ size: CGSize) -> some View {
        Path { p in
            let w = size.width, h = size.height
            p.move(to: CGPoint(x: w * 0.80, y: 0))
            p.addCurve(to: CGPoint(x: w * 0.72, y: h * 0.55),
                       control1: CGPoint(x: w * 0.92, y: h * 0.2),
                       control2: CGPoint(x: w * 0.6, y: h * 0.38))
            p.addCurve(to: CGPoint(x: w * 0.66, y: h),
                       control1: CGPoint(x: w * 0.84, y: h * 0.72),
                       control2: CGPoint(x: w * 0.56, y: h * 0.85))
        }
        .stroke(Theme.river, style: StrokeStyle(lineWidth: 64, lineCap: .round))
        .overlay {
            Path { p in
                let w = size.width, h = size.height
                p.move(to: CGPoint(x: w * 0.80, y: 0))
                p.addCurve(to: CGPoint(x: w * 0.72, y: h * 0.55),
                           control1: CGPoint(x: w * 0.92, y: h * 0.2),
                           control2: CGPoint(x: w * 0.6, y: h * 0.38))
                p.addCurve(to: CGPoint(x: w * 0.66, y: h),
                           control1: CGPoint(x: w * 0.84, y: h * 0.72),
                           control2: CGPoint(x: w * 0.56, y: h * 0.85))
            }
            .stroke(Color(hex: 0x7DB4FF).opacity(0.6), style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [18, 30]))
        }
        .allowsHitTesting(false)
    }

    private func waterfall(_ size: CGSize) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x9A9A9A)).frame(width: 120, height: 70)
            RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x7FD8F0)).frame(width: 44, height: 70)
            Ellipse().fill(.white.opacity(0.9)).frame(width: 70, height: 20).offset(y: 36)
        }
        .position(x: size.width * 0.80, y: size.height * 0.09)
        .allowsHitTesting(false)
    }

    private func bridge(_ size: CGSize) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 2).fill(Color(hex: 0xB07A45)).frame(width: 18, height: 56)
            }
        }
        .rotationEffect(.degrees(-10))
        .position(x: size.width * 0.70, y: size.height * 0.66)
        .shadow(color: .black.opacity(0.15), radius: 2, y: 3)
        .allowsHitTesting(false)
    }

    private func grassSpeckles(_ size: CGSize) -> some View {
        Canvas { ctx, s in
            var rng = SeededRandom(seed: 7)
            for _ in 0..<70 {
                let x = rng.next() * s.width, y = rng.next() * s.height
                let isFlower = rng.next() > 0.8
                let r: CGFloat = isFlower ? 4 : 3
                let rect = CGRect(x: x, y: y, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: rect), with: .color(isFlower ? .white : Color(hex: 0x7FBF55)))
                if isFlower {
                    ctx.fill(Path(ellipseIn: rect.insetBy(dx: 2.5, dy: 2.5)), with: .color(Theme.sun))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat((state >> 33) % 10_000) / 10_000
    }
}

/// Per-frame counters that shouldn't trigger a redraw when they change.
final class TickCounters {
    var idleTime: Double = 0
    var critterIdle = 0
}
