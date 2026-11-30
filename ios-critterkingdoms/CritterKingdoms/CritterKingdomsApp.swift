import SwiftUI

@main
struct CritterKingdomsApp: App {
    @State private var store = GameStore()
    @State private var crashReport: String?

    init() {
        CrashReporter.install()
        _crashReport = State(initialValue: CrashReporter.takeLastReport())
        // Fresh launch: the parent gate asks its math question again.
        UserDefaults.standard.removeObject(forKey: "parentUnlockedThisSession")
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if store.state.starter == nil {
                    StarterView()
                } else {
                    HomeView()
                }
            }
            .environment(store)
            .animation(.easeInOut, value: store.state.starter == nil)
            .sheet(isPresented: Binding(get: { crashReport != nil }, set: { if !$0 { crashReport = nil } })) {
                NavigationStack {
                    ScrollView {
                        Text(crashReport ?? "")
                            .font(.system(size: 11, design: .monospaced))
                            .textSelection(.enabled)
                            .padding()
                    }
                    .navigationTitle("Last crash")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Copy") { UIPasteboard.general.string = crashReport }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Close") { crashReport = nil }
                        }
                    }
                }
            }
        }
    }
}
