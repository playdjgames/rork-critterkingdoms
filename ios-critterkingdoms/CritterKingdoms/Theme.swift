import SwiftUI

enum Theme {
    static let cream = Color(hex: 0xFFF6E5)
    static let surface = Color.white
    static let leaf = Color(hex: 0x4CAF50)
    static let meadow = Color(hex: 0x9BD06E)
    static let meadowLight = Color(hex: 0xCDE8B0)
    static let river = Color(hex: 0x3B82F6)
    static let berry = Color(hex: 0xE8505B)
    static let sun = Color(hex: 0xFFC93C)
    static let ink = Color(hex: 0x2B2A33)
    static let bark = Color(hex: 0x8B5A2B)
    static let grassLight = Color(hex: 0x7CB342)
    static let grassDark = Color(hex: 0x558B2F)
    static let waterLight = Color(hex: 0x4FC3F7)
    static let waterDark = Color(hex: 0x0288D1)
    static let trunk = Color(hex: 0x5D4037)

    static func imageName(forSpecies species: String) -> String {
        switch species {
        case "Dragon": return "baby_dragon_sticker_small"
        case "Water": return "water_droplet_critter_small"
        case "Forest": return "leafy_bulb_critter_small"
        default: return "gray_rock_critter_sprout_small"
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// Chunky press feedback used by the big rounded buttons.
struct SquishButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Big, tall, green capsule for the primary buttons kids tap most.
struct BigKidButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.bold))
            .fontDesign(.rounded)
            .frame(minHeight: 56)
            .padding(.horizontal, 20)
            .background(Theme.leaf, in: .capsule)
            .foregroundStyle(.white)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
