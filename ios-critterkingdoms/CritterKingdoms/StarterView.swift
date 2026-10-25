import SwiftUI

struct StarterView: View {
    @Environment(GameStore.self) private var store
    @State private var chosen: String?
    @State private var name: String = ""

    private let starters: [(name: String, species: String)] = [
        ("Ember", "Dragon"),
        ("Bloop", "Water"),
        ("Sprout", "Forest")
    ]

    var body: some View {
        ZStack {
            Theme.cream.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 6) {
                        Text("Choose your Critter")
                            .font(.largeTitle.weight(.heavy))
                            .fontDesign(.rounded)
                            .foregroundStyle(Theme.ink)
                        Text("Your first friend in the kingdom")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, 32)

                    HStack(spacing: 12) {
                        ForEach(starters, id: \.name) { s in
                            starterButton(s.name, s.species)
                        }
                    }

                    if let chosen {
                        VStack(spacing: 16) {
                            TextField("Name", text: $name)
                                .font(.title3.weight(.semibold))
                                .fontDesign(.rounded)
                                .foregroundStyle(Theme.ink)
                                .tint(Theme.leaf)
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 14)
                                .padding(.horizontal, 12)
                                .background(Theme.surface, in: .rect(cornerRadius: 18))
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.leaf.opacity(0.35), lineWidth: 2))
                                .textInputAutocapitalization(.words)
                                .autocorrectionDisabled()

                            Button {
                                let species = starters.first { $0.name == chosen }?.species ?? "Forest"
                                let trimmed = name.trimmingCharacters(in: .whitespaces)
                                store.selectStarter(name: trimmed.isEmpty ? chosen : trimmed, species: species)
                            } label: {
                                Text("Confirm")
                                    .font(.title3.weight(.bold))
                                    .fontDesign(.rounded)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .foregroundStyle(.white)
                                    .background(Theme.leaf, in: .capsule)
                            }
                            .buttonStyle(SquishButtonStyle())
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: chosen)
        .sensoryFeedback(.selection, trigger: chosen)
    }

    private func starterButton(_ starterName: String, _ species: String) -> some View {
        let isSelected = chosen == starterName
        return Button {
            chosen = starterName
            name = starterName
        } label: {
            VStack(spacing: 6) {
                Image(Theme.imageName(forSpecies: species))
                    .resizable()
                    .scaledToFit()
                    .frame(height: 84)
                    .scaleEffect(isSelected ? 1.08 : 1)
                Text(starterName)
                    .font(.headline)
                    .fontDesign(.rounded)
                    .foregroundStyle(Theme.ink)
                Text(species)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isSelected ? Theme.meadowLight : Theme.surface, in: .rect(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Theme.leaf : Color.black.opacity(0.06), lineWidth: isSelected ? 3 : 1)
            )
        }
        .buttonStyle(SquishButtonStyle())
        .accessibilityLabel("\(starterName), \(species) critter")
    }
}
