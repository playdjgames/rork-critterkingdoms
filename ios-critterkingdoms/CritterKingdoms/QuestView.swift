import SwiftUI

struct QuestView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            ForEach(store.state.quests) { q in
                questRow(q)
                    .listRowBackground(q.progress >= q.goal ? Color.green.opacity(0.15) : nil)
            }
            Section {
                if store.state.quests.allSatisfy({ $0.progress >= $0.goal }) {
                    Text("All quests done! More coming soon.")
                        .font(.headline)
                        .foregroundStyle(.green)
                }
                Button("Back to Home") { dismiss() }
                    .font(.headline)
            }
        }
        .navigationTitle("Quests")
    }

    private func questRow(_ q: Quest) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(q.title).font(.headline)
                ProgressView(value: Double(q.progress), total: Double(q.goal))
                Text(q.progress >= q.goal ? "Done — \(q.reward)" : "\(q.progress)/\(q.goal) • \(q.reward)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if q.progress >= q.goal {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(.green)
            }
        }
    }
}
