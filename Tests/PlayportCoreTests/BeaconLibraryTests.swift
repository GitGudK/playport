import Foundation
import Testing
@testable import PlayportCore

@Test func fileImportPreservesSourceAndResumesProgress() throws {
    let folder = try TestFolder()
    let source = folder.root.appending(path: "Transferred.com")
    let original = try BeaconFixture.program()
    try original.write(to: source)

    let library = folder.library
    try library.install(from: source)
    #expect(library.isInstalled)
    var game = try library.openGame()
    try game.choose(.two)
    try library.save(game)

    var resumed = try library.openGame()
    #expect(resumed.transcript.contains("lower frequency"))
    try resumed.choose(.one)
    try resumed.choose(.two)
    #expect(resumed.status == .exited(0))
    #expect(try Data(contentsOf: source) == original)
}

@Test func rejectsChangedOversizedAndLinkedFilesWithoutOverwritingInstall() throws {
    let folder = try TestFolder()
    let library = folder.library
    try library.installDemo()

    let original = try BeaconFixture.program()
    let changed = folder.root.appending(path: "Changed.com")
    var otherBuild = original
    otherBuild[0] ^= 1
    try otherBuild.write(to: changed)
    #expect(throws: BeaconLibrary.LibraryError.differentBuild) { try library.install(from: changed) }

    try (original + Data([0])).write(to: changed)
    #expect(throws: BeaconLibrary.LibraryError.differentBuild) { try library.install(from: changed) }

    let symlink = folder.root.appending(path: "Linked.com")
    try FileManager.default.createSymbolicLink(at: symlink, withDestinationURL: changed)
    #expect(throws: BeaconLibrary.LibraryError.unsupportedFile) { try library.install(from: symlink) }
    #expect(try library.openGame().transcript.contains("Which receiver"))
}

@Test func removalCanKeepOrDeleteProgressAndRestartResetsIt() throws {
    let folder = try TestFolder()
    let library = folder.library
    try library.installDemo()
    var game = try library.openGame()
    try game.choose(.two)
    try library.save(game)

    try library.removeGame(keepProgress: true)
    #expect(!library.isInstalled)
    try library.installDemo()
    #expect(try library.openGame().transcript.contains("lower frequency"))

    try library.save(library.openGame(resuming: false))
    #expect(try !library.openGame().transcript.contains("lower frequency"))

    try library.removeGame(keepProgress: false)
    try library.removeGame(keepProgress: false)
    try library.installDemo()
    #expect(try !library.openGame().transcript.contains("lower frequency"))
}

private final class TestFolder {
    let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    var library: BeaconLibrary { BeaconLibrary(directory: root.appending(path: "library")) }

    init() throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: root)
    }
}
