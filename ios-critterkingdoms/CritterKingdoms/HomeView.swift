import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @State private var path = NavigationPath()
    @State private var wave = false
    @State private var dailyMessage: String? = nil
    @State private var dailyTask: Task<Void, Never>? = nil

    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { geo in
                let heroHeight = geo.size.height * 0.48
                ZStack(alignment: .top) {
                    Theme.cream.ignoresSafeArea()

                    hero(height: heroHeight + geo.safeAreaInsets.top)
                        .ignoresSafeArea(edges: .top)

                    ScrollView {
                        VStack(spacing: 14) {
                            Text("\(store.state.coins) coins")
                                .font(.headline)
                                .padding(.top, 8)
                            nextQuestCard
                            Button("Daily Gift") {
                                if store.claimDaily() {
                                    dailyMessage = "You got 10 coins!"
                                } else {
                                    dailyMessage = "Already claimed today"
                                }
                                clearDailyMessageLater()
                            }
                            .disabled(store.state.lastDaily != nil && Calendar.current.isDateInToday(store.state.lastDaily!))
                            if let dailyMessage {
                                Text(dailyMessage)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.leaf)
                                    .padding(.top, 4)
                            }
                            menuButton("Play", dest: "world", prominent: true) {
                                Image(systemName: "play.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                    .frame(width: 52, height: 52)
                                    .background(Color(hex: 0x3A9440), in: .circle)
                            }
                            menuButton("My Critters", dest: "book") {
                                Image("gray_rock_critter_sprout_small").resizable().scaledToFit().frame(width: 52, height: 52)
                            }
                            menuButton("Build", dest: "build") {
                                Image(systemName: "house.fill")
                                    .font(.title)
                                    .foregroundStyle(Theme.berry)
                                    .frame(width: 52, height: 52)
                            }
                            menuButton("Settings", dest: "settings") {
                                Image(systemName: "gearshape.fill")
                                    .font(.title)
                                    .foregroundStyle(Color(hex: 0x6B7280))
                                    .frame(width: 52, height: 52)
                            }
                            menuButton("Quests", dest: "quests") {
                                Image(systemName: "list.bullet")
                                    .font(.title)
                                    .foregroundStyle(Color(hex: 0x6B7280))
                                    .frame(width: 52, height: 52)
                            }
                            menuButton("Shop", dest: "shop") {
                                Image(systemName: "cart.fill")
                                    .font(.title)
                                    .foregroundStyle(Color(hex: 0x6B7280))
                                    .frame(width: 52, height: 52)
                            }
                            menuButton("Inventory", dest: "inventory") {
                                Image(systemName: "shippingbox.fill")
                                    .font(.title)
                                    .foregroundStyle(Color(hex: 0x6B7280))
                                    .frame(width: 52, height: 52)
                            }
                            menuButton("Forest", dest: "forest") {
                                Image(systemName: "tree.fill").font(.title).foregroundStyle(Color(hex: 0x2E7D32)).frame(width: 52, height: 52)
                            }
                            menuButton("Adventures", dest: "adventures") {
                                Image(systemName: "map.fill").font(.title).foregroundStyle(Color(hex: 0x6B7280)).frame(width: 52, height: 52)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 28)
                        .padding(.bottom, 24)
                        .frame(maxWidth: 560)
                        .frame(maxWidth: .infinity)
                        .background(
                            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                                .fill(Theme.cream)
                                .ignoresSafeArea(edges: .bottom)
                        )
                        .padding(.top, heroHeight - 24)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { dest in
                if dest == "world" { WorldView() }
                else if dest == "book" { CritterBookView() }
                else if dest == "build" { BuildView() }
                else if dest == "settings" { SettingsView() }
                else if dest == "quests" { QuestView() }
                else if dest == "shop" { StoreView() }
                else if dest == "inventory" { InventoryView() }
                else if dest == "forest" { ForestView() }
                else if dest == "adventures" { AdventureBuilderView() }
            }
        }
        .tint(Theme.leaf)
    }

    /// Clears the daily gift message after 2.5 seconds; a newer tap cancels the older timer.
    private func clearDailyMessageLater() {
        dailyTask?.cancel()
        dailyTask = Task {
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled else { return }
            dailyMessage = nil
        }
    }

    // MARK: - Next quest card

    /// The first quest that isn't finished yet — always tells the kid exactly what to do next.
    private var nextQuest: Quest? {
        store.state.quests.first(where: { $0.progress < $0.goal })
    }

    /// Where each quest is done: the meadow covers feed/play/find/coins, explore is in the forest.
    private func questDestination(_ id: String) -> String {
        switch id {
        case "build": return "build"
        case "explore": return "forest"
        default: return "world"
        }
    }

    private var nextQuestCard: some View {
        VStack(spacing: 10) {
            if let q = nextQuest {
                Text(q.title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                ProgressView(value: Double(q.progress), total: Double(q.goal))
                    .tint(Theme.leaf)
                Text("\(q.progress)/\(q.goal)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Go do it") {
                    path.append(questDestination(q.id))
                }
                .buttonStyle(BigKidButtonStyle())
            } else {
                Text("All quests finished! You are a great friend.")
                    .font(.headline)
                    .foregroundStyle(Theme.leaf)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Theme.meadowLight, in: .rect(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Theme.leaf, lineWidth: 2)
        )
    }

    private func hero(height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Image("meadow_castle_river_bridge_small")
                .resizable()
                .scaledToFill()
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .clipped()

            Image(Theme.imageName(forSpecies: store.state.starter?.species ?? "Dragon"))
                .resizable()
                .scaledToFit()
                .frame(height: height * 0.5)
                .rotationEffect(.degrees(wave ? 3 : -3), anchor: .bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 36)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { wave = true }
                }

            VStack(alignment: .leading, spacing: 0) {
                Text("Welcome back,")
                    .font(.title2.weight(.bold))
                Text("\(store.state.starter?.name ?? "friend")!")
                    .font(.system(size: 44, weight: .heavy))
            }
            .fontDesign(.rounded)
            .foregroundStyle(Theme.ink)
            .shadow(color: .white.opacity(0.7), radius: 6)
            .padding(.horizontal, 24)
            .safeAreaPadding(.top)
            .padding(.top, 12)
        }
        .frame(height: height)
    }

    private func menuButton<Icon: View>(_ title: String, dest: String, prominent: Bool = false, @ViewBuilder icon: () -> Icon) -> some View {
        Button { path.append(dest) } label: {
            HStack(spacing: 18) {
                icon()
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .opacity(0.7)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Capsule())
        }
        .buttonStyle(BigKidButtonStyle())
        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
        .sensoryFeedback(.impact(weight: .light), trigger: path.count)
    }
}

struct SettingsView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(get: { store.state.musicOn }, set: {
                    store.state.musicOn = $0
                    store.save()
                    if $0 { AudioManager.shared.playMusic() } else { AudioManager.shared.stopMusic() }
                })) {
                    Label("Music", systemImage: "music.note")
                }
                Toggle(isOn: Binding(get: { store.state.sfxOn }, set: { store.state.sfxOn = $0; store.save() })) {
                    Label("Sound Effects", systemImage: "speaker.wave.2.fill")
                }
            }
        }
        .tint(Theme.leaf)
        .scrollContentBackground(.hidden)
        .background(Theme.cream.ignoresSafeArea())
        .navigationTitle("Settings")
    }
}
