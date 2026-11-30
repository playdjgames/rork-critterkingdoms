import SwiftUI

struct BuildView: View {
    @Environment(GameStore.self) private var store
    @State private var selected = ItemKind.tree
    @State private var placeTick = 0
    @State private var questToast: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                tool(ItemKind.tree, "Tree") { BuildItemArt(kind: ItemKind.tree, size: 30) }
                tool(ItemKind.rock, "Rock") { BuildItemArt(kind: ItemKind.rock, size: 30) }
                tool(ItemKind.toy, "Toy") { BuildItemArt(kind: ItemKind.toy, size: 30) }
                Button {
                    withAnimation(.spring) { store.undo() }
                } label: {
                    toolLabel("Undo", selected: false) {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(height: 30)
                    }
                }
                .buttonStyle(SquishButtonStyle())
                .disabled(store.state.placed.isEmpty)
                .opacity(store.state.placed.isEmpty ? 0.4 : 1)
            }
            .padding(6)
            .background(Theme.surface, in: .rect(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.black.opacity(0.06)))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            ZStack {
                Theme.meadow
                Canvas { ctx, s in
                    var rng = SeededRandom(seed: 21)
                    for _ in 0..<60 {
                        let r = CGRect(x: rng.next() * s.width, y: rng.next() * s.height, width: 6, height: 6)
                        ctx.fill(Path(ellipseIn: r), with: .color(Color(hex: 0x7FBF55)))
                    }
                }
                .allowsHitTesting(false)

                ForEach(store.state.placed) { item in
                    PlacedItemIcon(kind: item.kind)
                        .position(x: item.x, y: item.y)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .clipped()
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    store.place(kind: selected, x: v.location.x, y: v.location.y)
                }
                store.progressQuest("build")
                if store.celebrateQuest("build") { show("Quest complete! +\(store.rewardAmount(for: "build")) coins"); AudioManager.shared.playQuestComplete() }
                placeTick += 1
            })
            .ignoresSafeArea(edges: .bottom)
            .overlay(alignment: .top) {
                if let questToast {
                    Label(questToast, systemImage: "star.fill")
                        .font(.subheadline.weight(.semibold))
                        .fontDesign(.rounded)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: .capsule)
                        .background(Color.white.opacity(0.5), in: .capsule)
                        .padding(.top, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .allowsHitTesting(false)
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: questToast)
        }
        .background(Theme.cream.ignoresSafeArea())
        .navigationTitle("Build")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(weight: .light), trigger: placeTick)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func show(_ message: String) {
        questToast = message
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            if questToast == message { questToast = nil }
        }
    }

    private func tool<Art: View>(_ kind: String, _ title: String, @ViewBuilder art: () -> Art) -> some View {
        let a = art()
        return Button { selected = kind } label: {
            toolLabel(title, selected: selected == kind) { a }
        }
        .buttonStyle(SquishButtonStyle())
        .accessibilityAddTraits(selected == kind ? .isSelected : [])
    }

    private func toolLabel<Art: View>(_ title: String, selected: Bool, @ViewBuilder art: () -> Art) -> some View {
        VStack(spacing: 4) {
            art()
            Text(title)
                .font(.caption.weight(.semibold))
                .fontDesign(.rounded)
                .foregroundStyle(selected ? Theme.leaf : Theme.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(selected ? Theme.meadowLight.opacity(0.7) : .clear, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? Theme.leaf : .clear, lineWidth: 2))
    }
}

/// Icon for a placed item, shared by the Build canvas and the Meadow world.
struct PlacedItemIcon: View {
    let kind: String

    var body: some View {
        Group {
            switch kind {
            case ItemKind.tree:
                Image(systemName: "tree.fill").font(.title).foregroundStyle(.green)
            case ItemKind.rock:
                Image(systemName: "mountain.2.fill").font(.title).foregroundStyle(.gray)
            case ItemKind.toy:
                Image(systemName: "figure.play").font(.title).foregroundStyle(.purple)
            default:
                Circle().fill(.gray).frame(width: 30)
            }
        }
        .frame(width: 36, height: 36)
    }
}

/// Simple illustrated shapes for the buildable items.
struct BuildItemArt: View {
    let kind: String
    let size: CGFloat

    var body: some View {
        Group {
            switch kind {
            case ItemKind.tree:
                ZStack {
                    RoundedRectangle(cornerRadius: 2).fill(Theme.bark)
                        .frame(width: size * 0.18, height: size * 0.4).offset(y: size * 0.28)
                    Circle().fill(Color(hex: 0x3E8E41)).frame(width: size * 0.62).offset(x: -size * 0.14, y: size * 0.02)
                    Circle().fill(Color(hex: 0x3E8E41)).frame(width: size * 0.6).offset(x: size * 0.15, y: size * 0.03)
                    Circle().fill(Theme.leaf).frame(width: size * 0.62).offset(y: -size * 0.14)
                }
            case ItemKind.rock:
                ZStack {
                    Ellipse().fill(Color(hex: 0x8E9196)).frame(width: size * 0.85, height: size * 0.6).offset(y: size * 0.08)
                    Ellipse().fill(Color(hex: 0xB4B7BC)).frame(width: size * 0.45, height: size * 0.25).offset(x: -size * 0.1, y: -size * 0.04)
                    Ellipse().fill(Color(hex: 0x7A7D82)).frame(width: size * 0.3, height: size * 0.22).offset(x: size * 0.32, y: size * 0.24)
                }
            default:
                ZStack {
                    Circle().fill(.white)
                    Rectangle().fill(Theme.berry).frame(width: size * 0.22)
                    Rectangle().fill(Theme.berry).frame(height: size * 0.22).rotationEffect(.degrees(60))
                }
                .frame(width: size * 0.7, height: size * 0.7)
                .clipShape(Circle())
                .overlay(Circle().stroke(.black.opacity(0.1)))
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.15), radius: 2, y: 2)
    }
}
