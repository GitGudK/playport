import PlayportCore
import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    let library: BeaconLibrary

    @State private var installed: Bool
    @State private var choosingFile = false
    @State private var importing = false
    @State private var confirmingRemoval = false
    @State private var message: String?

    init(library: BeaconLibrary) {
        self.library = library
        _installed = State(initialValue: library.isInstalled)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Library") {
                    if installed {
                        NavigationLink(BeaconFixture.title) {
                            BeaconGameView(library: library)
                        }
                    } else {
                        Text("No Games Installed")
                            .foregroundStyle(.secondary)
                        Button("Install Demo") { update { try library.installDemo() } }
                    }
                    Button("Import from Files") { choosingFile = true }
                    if importing {
                        ProgressView("Checking game file")
                    }
                }
                .disabled(importing)

                if installed {
                    Section {
                        Button("Remove Game", role: .destructive) {
                            confirmingRemoval = true
                        }
                        .disabled(importing)
                    }
                }
            }
            .navigationTitle("Playport")
            .fileImporter(isPresented: $choosingFile, allowedContentTypes: [.item]) { result in
                switch result {
                case .success(let file):
                    importFile(file)
                case .failure(let error):
                    message = error.localizedDescription
                }
            }
            .confirmationDialog("Remove Beacon Rescue?", isPresented: $confirmingRemoval, titleVisibility: .visible) {
                Button("Remove and Keep Progress") {
                    update { try library.removeGame(keepProgress: true) }
                }
                Button("Remove and Delete Progress", role: .destructive) {
                    update { try library.removeGame(keepProgress: false) }
                }
            }
            .alert("Playport", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )) {
                Button("OK") { message = nil }
            } message: {
                Text(message ?? "")
            }
        }
    }

    private func update(_ operation: () throws -> Void) {
        do {
            try operation()
            installed = library.isInstalled
        } catch {
            message = error.localizedDescription
            installed = library.isInstalled
        }
    }

    private func importFile(_ file: URL) {
        importing = true
        Task {
            defer { importing = false }
            do {
                try await Task.detached(priority: .userInitiated) {
                    try importFromFileProvider(file, into: library)
                }.value
                installed = library.isInstalled
            } catch {
                message = error.localizedDescription
            }
        }
    }
}

private func importFromFileProvider(_ file: URL, into library: BeaconLibrary) throws {
    let hasAccess = file.startAccessingSecurityScopedResource()
    defer {
        if hasAccess { file.stopAccessingSecurityScopedResource() }
    }
    var error: NSError?
    var result: Result<Void, Error>?
    NSFileCoordinator().coordinate(readingItemAt: file, options: [], error: &error) { readableURL in
        result = Result { try library.install(from: readableURL) }
    }
    if let error { throw error }
    guard let result else { throw CocoaError(.fileReadUnknown) }
    try result.get()
}
