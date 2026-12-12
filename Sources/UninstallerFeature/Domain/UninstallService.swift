import Darwin
import Foundation
import RocketMacCore

/// Uninstalls apps and their leftovers, moving everything to the Trash.
///
/// The apps are removed from Privacy & Security first, while macOS can still find them by their
/// bundle ID. The launchd jobs of the property lists to remove are unloaded first, so they stop running.
/// Leftovers in folders shared by every user, such as `/Library`, are moved in one batch
/// behind a single administrator password prompt, together with the unloading of their jobs
/// and the app bundles the user can't move, such as one owned by root. Only items inside the
/// system leftover locations (see `SystemLeftoverPolicy`) and bundles in the application folders
/// (see `AppBundlePolicy`) are ever moved that way. The rest is moved as the user.
public struct UninstallService: Uninstalling {
    private let cleanupService: CleanupService
    private let systemMover: any PrivilegedTrashMoving
    private let commandRunner: any CommandRunning
    private let privacy: any PrivacyPermissionResetting
    private let policy: SystemLeftoverPolicy
    private let bundlePolicy: AppBundlePolicy
    private let movability: any ItemMovabilityChecking
    private let userID: UInt32

    public init(
        cleanupService: CleanupService,
        systemMover: any PrivilegedTrashMoving,
        commandRunner: any CommandRunning,
        privacy: any PrivacyPermissionResetting,
        policy: SystemLeftoverPolicy,
        bundlePolicy: AppBundlePolicy,
        movability: any ItemMovabilityChecking,
        userID: UInt32 = getuid()
    ) {
        self.cleanupService = cleanupService
        self.systemMover = systemMover
        self.commandRunner = commandRunner
        self.privacy = privacy
        self.policy = policy
        self.bundlePolicy = bundlePolicy
        self.movability = movability
        self.userID = userID
    }

    @concurrent
    public func uninstall(_ plan: UninstallPlan) async -> UninstallReport {
        var report = UninstallReport()
        for app in plan.privacyResets where !Task.isCancelled {
            if await !privacy.resetPermissions(of: app) {
                report.unresetPrivacyAppNames.append(app.name)
            }
        }
        let administratorBundles = administratorBundles(in: plan)
        let userItems = plan.userItems.filter { !administratorBundles.contains($0) }
        await unloadUserLaunchJobs(plan.userLaunchJobs)
        report.cleanup.merge(await moveAsAdministrator(plan.systemLeftovers, bundles: administratorBundles))
        guard !Task.isCancelled else { return report }
        report.cleanup.merge(await cleanupService.clean(userItems))
        return report
    }

    public func administratorItemCount(in plan: UninstallPlan) -> Int {
        plan.systemLeftovers.count + administratorBundles(in: plan).count
    }

    /// The app bundles the user can't move, which may be moved with the password instead of
    /// asking Finder, so the password is asked for once.
    private func administratorBundles(in plan: UninstallPlan) -> [CleanableItem] {
        plan.appBundles.filter { bundlePolicy.allows($0.url) && !movability.userCanMove($0.url) }
    }

    /// Unloads the jobs as the user. A job that isn't loaded fails to unload, which is fine.
    private func unloadUserLaunchJobs(_ leftovers: [Leftover]) async {
        for command in leftovers.compactMap({ LaunchJobBootout.command(for: $0, userID: userID) }) {
            _ = try? await commandRunner.run(command.executable, arguments: command.arguments)
        }
    }

    private func moveAsAdministrator(_ leftovers: [Leftover], bundles: [CleanableItem]) async -> CleanupReport {
        var report = CleanupReport()
        let allowed = leftovers.filter { policy.allows($0.item.url) }
        for leftover in leftovers where !policy.allows(leftover.item.url) {
            report.recordFailure(leftover.item, error: UninstallError.outsideSystemFolders)
        }
        let items = bundles + allowed.map(\.item)
        guard !items.isEmpty, !Task.isCancelled else { return report }
        let unloads = allowed.compactMap { LaunchJobBootout.command(for: $0, userID: userID) }.map { [$0] }
        report.merge(await systemMover.moveToTrash(items, after: unloads))
        return report
    }
}

/// Why the uninstaller refused to remove an item. Shown only as a technical detail.
public enum UninstallError: LocalizedError, Equatable, Sendable {
    /// The item isn't inside a folder the uninstaller may change with the administrator password.
    case outsideSystemFolders

    public var errorDescription: String? {
        switch self {
        case .outsideSystemFolders: "RocketMac only removes items inside the system folders it searches."
        }
    }
}
