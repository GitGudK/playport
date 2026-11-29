import Foundation

public enum BeaconFixture {
    public static let title = "Beacon Rescue"
    public static let filename = "BEACON.COM"

    public static func program() throws -> Data {
        guard let url = Bundle.module.url(forResource: filename, withExtension: nil) else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try Data(contentsOf: url)
    }
}
