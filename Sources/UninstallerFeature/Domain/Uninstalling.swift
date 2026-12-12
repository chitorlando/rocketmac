import RocketMacCore

/// Carries out an uninstall: everything it removes goes to the Trash.
public protocol Uninstalling: Sendable {
    func uninstall(_ plan: UninstallPlan) async -> CleanupReport
}
