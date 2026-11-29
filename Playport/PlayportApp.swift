import PlayportCore
import SwiftUI

@main
struct PlayportApp: App {
    private let library: BeaconLibrary

    init() {
        var storage = URL.applicationSupportDirectory.appending(path: "Playport")
        #if DEBUG
        if let id = ProcessInfo.processInfo.environment["PLAYPORT_TEST_LIBRARY"],
           let testID = UUID(uuidString: id) {
            storage = FileManager.default.temporaryDirectory.appending(path: testID.uuidString)
        }
        #endif
        library = BeaconLibrary(directory: storage)
    }

    var body: some Scene {
        WindowGroup {
            LibraryView(library: library)
        }
    }
}
