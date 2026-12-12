/// The names an app's vendor goes by, which its folders in the Library usually start with,
/// such as "Logi" and ".logishrd" for Logitech's "com.logi.ghub".
public struct VendorIdentity: Hashable, Sendable {
    /// First components of bundle IDs that name a domain or a code host, not the vendor.
    private static let genericComponents: Set<String> = [
        "com", "org", "net", "io", "co", "app", "dev", "me", "info", "biz", "edu", "gov",
        "de", "uk", "fr", "es", "it", "nl", "se", "no", "fi", "dk", "ch", "at", "be", "pl",
        "ru", "jp", "cn", "kr", "tw", "hk", "in", "au", "ca", "us", "eu", "br", "cz",
        "github", "gitlab", "bitbucket", "sourceforge"
    ]
    /// Vendors whose folders hold macOS's own files, which the uninstaller never offers.
    private static let excludedVendors: Set<String> = ["apple"]
    /// Shorter names are too generic to recognize a vendor's folders by.
    static let minimumLength = 3

    /// The vendor component of the bundle ID, lowercased, such as "logi".
    public let bundleIDToken: String?
    /// The developer the copyright names, lowercased, such as "logitech".
    public let developerName: String?

    public init(app: AppBundleInfo) {
        bundleIDToken = Self.token(fromBundleID: app.bundleID)
        developerName = app.developerName
            .map { $0.lowercased() }
            .flatMap { $0.count >= Self.minimumLength && !Self.excludedVendors.contains($0) ? $0 : nil }
    }

    /// The first component of the bundle ID that isn't generic, such as "logi" in "com.logi.ghub".
    static func token(fromBundleID bundleID: String) -> String? {
        let components = bundleID.lowercased().split(separator: ".").map(String.init)
        guard let token = components.dropLast().first(where: { !genericComponents.contains($0) }),
              token.count >= minimumLength,
              !excludedVendors.contains(token)
        else { return nil }
        return token
    }

    /// How a folder's name points to this vendor: ignoring a leading dot and case, it equals or
    /// starts with the bundle ID token, which is clear, or the developer name, which is only
    /// possible. `nil` when it points to neither.
    public func confidence(inFolderNamed folderName: String) -> LeftoverConfidence? {
        let name = String(folderName.drop { $0 == "." }).lowercased()
        if let bundleIDToken, name.hasPrefix(bundleIDToken) { return .clear }
        if let developerName, name.hasPrefix(developerName) { return .possible }
        return nil
    }
}
