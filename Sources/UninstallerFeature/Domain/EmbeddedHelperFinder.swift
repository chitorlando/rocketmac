import Foundation
import RocketMacCore

/// Finds the bundle IDs of the helpers an app embeds, which macOS lists in Privacy & Security
/// on their own, such as "Agente de Logitech G HUB" inside `lghub.app`.
///
/// It looks at the apps in `Contents/MacOS`, `Contents/Helpers` and `Contents/Library/LoginItems`,
/// and at the privileged helpers in `Contents/Library/LaunchServices`, which are named after
/// their bundle ID. Only helpers of the app's own vendor count: a framework's helper, such as
/// Sparkle's updater, is shared with every app that embeds it.
public struct EmbeddedHelperFinder: Sendable {
    static let helperFolders = ["Contents/MacOS", "Contents/Helpers", "Contents/Library/LoginItems"]
    static let launchServicesFolder = "Contents/Library/LaunchServices"
    private static let appExtension = "app"
    /// Bundle IDs have at least this many components, such as "com.example.helper".
    private static let minimumBundleIDComponents = 3

    private let reader: any DirectoryReading
    private let infoReader: any AppInfoReading

    public init(reader: any DirectoryReading = LocalDirectoryReader(), infoReader: any AppInfoReading = InfoPlistReader()) {
        self.reader = reader
        self.infoReader = infoReader
    }

    /// The helpers' bundle IDs, once each and without the app's own.
    public func helperBundleIDs(of app: AppBundleInfo) -> [String] {
        let embeddedApps = Self.helperFolders
            .flatMap { children(of: app.url.appending(path: $0)) }
            .filter { $0.pathExtension.lowercased() == Self.appExtension }
            .compactMap { infoReader.info(forAppAt: $0)?.bundleID }
        let privilegedHelpers = children(of: app.url.appending(path: Self.launchServicesFolder))
            .map(\.lastPathComponent)
            .filter { $0.split(separator: ".").count >= Self.minimumBundleIDComponents }
        var seen: Set<String> = [app.bundleID.lowercased()]
        return (embeddedApps + privilegedHelpers)
            .filter { isOfTheSameVendor($0, as: app) && seen.insert($0.lowercased()).inserted }
    }

    private func children(of folder: URL) -> [URL] {
        (try? reader.childItems(of: folder)) ?? []
    }

    /// Whether the helper's bundle ID starts like the app's up to its vendor, such as
    /// "com.logi." for "com.logi.ghub", or extends the app's when it names no vendor.
    private func isOfTheSameVendor(_ bundleID: String, as app: AppBundleInfo) -> Bool {
        guard let vendor = VendorIdentity.token(fromBundleID: app.bundleID) else {
            return bundleID.isNamed(afterBundleID: app.bundleID)
        }
        let components = app.bundleID.lowercased().split(separator: ".").map(String.init)
        guard let vendorIndex = components.firstIndex(of: vendor) else { return false }
        let prefix = components[...vendorIndex].joined(separator: ".")
        return bundleID.lowercased().hasPrefix(prefix + ".")
    }
}
