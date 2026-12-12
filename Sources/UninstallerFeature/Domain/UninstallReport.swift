import RocketMacCore

/// What an uninstall did: what went to the Trash, and which apps are still listed in
/// Privacy & Security, which the user must remove by hand.
public struct UninstallReport: Equatable, Sendable {
    public var cleanup: CleanupReport
    /// Names of the apps whose permissions couldn't be reset, in the order they were uninstalled.
    public var unresetPrivacyAppNames: [String]

    public init(cleanup: CleanupReport = CleanupReport(), unresetPrivacyAppNames: [String] = []) {
        self.cleanup = cleanup
        self.unresetPrivacyAppNames = unresetPrivacyAppNames
    }
}
