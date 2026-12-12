import Foundation

/// A folder of a leftover location named after a vendor, such as `Application Support/Logi`,
/// with the items it holds.
public struct VendorFolder: Hashable, Sendable {
    public let url: URL
    public let location: LeftoverLocation
    public let children: [URL]

    public init(url: URL, location: LeftoverLocation, children: [URL]) {
        self.url = url
        self.location = location
        self.children = children
    }
}
