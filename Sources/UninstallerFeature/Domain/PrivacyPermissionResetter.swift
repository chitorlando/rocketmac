import Foundation
import RocketMacCore

/// Resets the Privacy & Security permissions of an app and of each helper it embeds, with
/// `tccutil reset All <bundle ID>`.
public struct PrivacyPermissionResetter: PrivacyPermissionResetting {
    static let tccutil = URL(filePath: "/usr/bin/tccutil")

    private let runner: any CommandRunning
    private let helpers: EmbeddedHelperFinder

    public init(runner: any CommandRunning = CommandRunner(), helpers: EmbeddedHelperFinder = EmbeddedHelperFinder()) {
        self.runner = runner
        self.helpers = helpers
    }

    public func resetPermissions(of app: AppBundleInfo) async -> Bool {
        var didReset = true
        for bundleID in [app.bundleID] + helpers.helperBundleIDs(of: app) {
            do {
                try await runner.run(Self.tccutil, arguments: ["reset", "All", bundleID])
            } catch {
                didReset = false
            }
        }
        return didReset
    }
}
