import Darwin
import Foundation

public struct BeaconGame {
    public enum Choice: UInt8, CaseIterable {
        case one = 49
        case two = 50
    }

    private(set) var history: [Choice] = []
    private var session: DOSSession

    public var transcript: String { session.transcript }
    public var status: DOSSession.Status { session.status }

    init(program: Data, progress: Data = Data()) throws {
        session = try DOSSession(program: program)
        for key in progress {
            guard let choice = Choice(rawValue: key), status == .awaitingKey else {
                throw BeaconLibrary.LibraryError.invalidProgress
            }
            try choose(choice)
        }
    }

    public mutating func choose(_ choice: Choice) throws {
        guard status == .awaitingKey else { return }
        try session.press(choice.rawValue)
        history.append(choice)
    }
}

public struct BeaconLibrary: Sendable {
    public enum LibraryError: LocalizedError, Equatable {
        case unsupportedFile
        case differentBuild
        case invalidProgress

        public var errorDescription: String? {
            switch self {
            case .unsupportedFile: "Select the original BEACON.COM file."
            case .differentBuild: "This file does not match the supported Beacon Rescue build."
            case .invalidProgress: "The saved progress could not be read. Start a new game to reset it."
            }
        }
    }

    private let directory: URL
    private var installedProgram: URL { directory.appending(path: BeaconFixture.filename) }
    private var progressFile: URL { directory.appending(path: "beacon-rescue-v1.progress") }

    public init(directory: URL) {
        self.directory = directory
    }

    public var isInstalled: Bool {
        FileManager.default.fileExists(atPath: installedProgram.path)
    }

    public func installDemo() throws {
        try install(from: BeaconFixture.fileURL())
    }

    public func install(from source: URL) throws {
        guard source.isFileURL, source.pathExtension.lowercased() == "com" else {
            throw LibraryError.unsupportedFile
        }
        let program = try Self.verifiedProgram(at: source)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try program.write(to: installedProgram, options: .atomic)
    }

    public func openGame(resuming: Bool = true) throws -> BeaconGame {
        let program = try Self.verifiedProgram(at: installedProgram)
        var progress = Data()
        if resuming && FileManager.default.fileExists(atPath: progressFile.path) {
            do {
                progress = try Self.read(progressFile, maxCount: 3)
            } catch {
                throw LibraryError.invalidProgress
            }
        }
        return try BeaconGame(program: program, progress: progress)
    }

    public func save(_ game: BeaconGame) throws {
        try Data(game.history.map(\.rawValue)).write(to: progressFile, options: .atomic)
    }

    public func removeGame(keepProgress: Bool) throws {
        try removeIfPresent(installedProgram)
        if !keepProgress {
            try removeIfPresent(progressFile)
        }
    }

    private func removeIfPresent(_ url: URL) throws {
        do {
            try FileManager.default.removeItem(at: url)
        } catch let error as CocoaError where error.code == .fileNoSuchFile {
            return
        }
    }

    private static func verifiedProgram(at url: URL) throws -> Data {
        let expected = try BeaconFixture.program()
        let file = try read(url, maxCount: expected.count)
        guard file == expected else {
            throw LibraryError.differentBuild
        }
        return file
    }

    private static func read(_ url: URL, maxCount: Int) throws -> Data {
        let descriptor = url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return -1 as Int32 }
            return Darwin.open(path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK)
        }
        guard descriptor >= 0 else {
            throw LibraryError.unsupportedFile
        }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        defer { try? handle.close() }

        var information = stat()
        guard fstat(descriptor, &information) == 0,
              (information.st_mode & S_IFMT) == S_IFREG else {
            throw LibraryError.unsupportedFile
        }
        guard information.st_size <= maxCount else {
            throw LibraryError.differentBuild
        }

        var data = Data()
        while let chunk = try handle.read(upToCount: maxCount + 1 - data.count), !chunk.isEmpty {
            data.append(chunk)
            guard data.count <= maxCount else {
                throw LibraryError.differentBuild
            }
        }
        return data
    }
}
