import SwiftUI

@main
struct PlayportApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ContentUnavailableView(
                    "No Games Installed",
                    systemImage: "gamecontroller"
                )
                .navigationTitle("Playport")
            }
        }
    }
}
