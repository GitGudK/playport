import Foundation

public enum BeaconFixture {
    public static let title = "Beacon Rescue"
    public static let filename = "BEACON.COM"

    public static func program() throws -> Data {
        try Data(contentsOf: fileURL())
    }

    static func fileURL() throws -> URL {
        guard let url = Bundle.module.url(forResource: filename, withExtension: nil) else {
            throw CocoaError(.fileNoSuchFile)
        }
        return url
    }
}
