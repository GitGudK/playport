import PlayportCore
import SwiftUI

struct BeaconGameView: View {
    let library: BeaconLibrary

    @State private var game: BeaconGame?
    @State private var message: String?

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let game {
                        Text(game.transcript)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .accessibilityIdentifier("game-transcript")
                    }
                    if let message {
                        Text(message)
                            .foregroundStyle(.secondary)
                    }
                    Color.clear.frame(height: 1).id("transcript-end")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .onChange(of: game?.transcript) {
                scroll.scrollTo("transcript-end", anchor: .bottom)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                if game?.status == .awaitingKey {
                    Button("1") { choose(.one) }
                    Button("2") { choose(.two) }
                }
                Spacer()
                Button("Restart") { open(resuming: false) }
            }
            .buttonStyle(.bordered)
            .padding()
            .background(.bar)
        }
        .navigationTitle(BeaconFixture.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if game == nil { open(resuming: true) }
        }
    }

    private func open(resuming: Bool) {
        do {
            let next = try library.openGame(resuming: resuming)
            if !resuming { try library.save(next) }
            game = next
            message = nil
        } catch {
            message = error.localizedDescription
        }
    }

    private func choose(_ choice: BeaconGame.Choice) {
        guard var next = game else { return }
        do {
            try next.choose(choice)
            try library.save(next)
            game = next
            message = nil
        } catch {
            message = error.localizedDescription
        }
    }
}
