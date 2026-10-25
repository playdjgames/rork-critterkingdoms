import SwiftUI

struct QuestView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        List {
            ForEach(store.state.quests) { q in
                VStack(alignment: .leading, spacing: 6) {
                    Text(q.title).font(.headline)
                    ProgressView(value: Double(q.progress), total: Double(q.goal))
                    Text(q.progress >= q.goal ? "Done — \(q.reward)" : "\(q.progress)/\(q.goal) • \(q.reward)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                if store.state.quests.allSatisfy({ $0.progress >= $0.goal }) {
                    Text("All quests done! More coming soon.")
                        .font(.headline)
                        .foregroundStyle(.green)
                }
            }
        }
        .navigationTitle("Quests")
    }
}
