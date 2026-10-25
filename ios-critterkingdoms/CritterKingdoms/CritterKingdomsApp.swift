import SwiftUI

@main
struct CritterKingdomsApp: App {
    @State private var store = GameStore()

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
        }
    }
}
