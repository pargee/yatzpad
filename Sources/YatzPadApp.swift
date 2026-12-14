import SwiftUI

@main
struct YatzPadApp: App {
    @State private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        NavigationStack {
            if store.game != nil {
                ScorecardView()
            } else {
                NewGameView()
            }
        }
    }
}
