import Foundation

/// Every folder where apps leave files behind: the user's Library, and the folders of
/// `/Library` and the installer receipts shared by every user. `/System` is never searched.
public enum LeftoverCatalog {
    /// The folder where the macOS installer keeps the receipts of the packages it installed.
    public static let receiptsFolder = URL(filePath: "/private/var/db/receipts")

    public static func userLocations(home: URL) -> [LeftoverLocation] {
        let library = home.appending(path: "Library")
        let identified: [MatchRule] = [.bundleID, .bundleIDPrefix]
        let named: [MatchRule] = [.bundleID, .bundleIDPrefix, .appName]

        func location(_ path: String, _ kind: LeftoverKind, _ rules: [MatchRule]) -> LeftoverLocation {
            LeftoverLocation(url: library.appending(path: path), kind: kind, rules: rules)
        }

        return [
            location("Application Support", .applicationSupport, named),
            location("Caches", .caches, named),
            location("Preferences", .preferences, identified),
            location("Preferences/ByHost", .preferences, identified),
            location("Containers", .containers, identified),
            location("Group Containers", .groupContainers, [.groupContainer]),
            location("Saved Application State", .savedState, [.bundleID]),
            location("Logs", .logs, named),
            location("HTTPStorages", .webData, identified),
            location("WebKit", .webData, identified),
            location("Cookies", .webData, [.bundleID]),
            location("LaunchAgents", .launchAgents, identified),
            location("Application Scripts", .scripts, identified)
        ]
    }

    /// Folders shared by every user, whose items need the administrator password to move.
    ///
    /// Matching is strict there: only the bundle ID, names that extend it and, for launchd
    /// property lists, the job's label or program. An app's name alone could be anyone's.
    public static func systemLocations(
        library: URL = URL(filePath: "/Library"),
        receipts: URL = receiptsFolder
    ) -> [LeftoverLocation] {
        let identified: [MatchRule] = [.bundleID, .bundleIDPrefix]
        let launched: [MatchRule] = identified + [.launchJob]

        func location(_ path: String, _ kind: LeftoverKind, _ rules: [MatchRule]) -> LeftoverLocation {
            LeftoverLocation(url: library.appending(path: path), kind: kind, rules: rules, scope: .system)
        }

        return [
            location("Application Support", .applicationSupport, identified),
            location("Caches", .caches, identified),
            location("Preferences", .preferences, identified),
            location("Logs", .logs, identified),
            location("LaunchAgents", .launchAgents, launched),
            location("LaunchDaemons", .launchDaemons, launched),
            location("PrivilegedHelperTools", .privilegedHelpers, identified),
            LeftoverLocation(url: receipts, kind: .receipts, rules: identified, scope: .system)
        ]
    }
}
