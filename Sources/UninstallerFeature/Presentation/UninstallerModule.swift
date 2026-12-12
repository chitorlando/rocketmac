import Combine
import Foundation
import RocketMacCore
import RocketMacUI
import SwiftUI

/// Entry point of the uninstaller feature for the app shell.
@MainActor
public final class UninstallerModule: FeatureModule {
    public let id = "uninstaller"
    public let title = String(localized: "Uninstaller", bundle: .module, comment: "Feature name in the sidebar.")
    public let symbolName = "app.badge.checkmark"
    public let theme = FeatureTheme.uninstaller
    public let section = FeatureSection.applications

    private let viewModel: UninstallerViewModel

    public init(viewModel: UninstallerViewModel) {
        self.viewModel = viewModel
    }

    public func makeView() -> AnyView {
        AnyView(UninstallerView(viewModel: viewModel, theme: theme))
    }

    /// The end of each uninstall that moved something to the Trash.
    public var soundEffects: AnyPublisher<SoundEffect, Never> {
        viewModel.$phase.soundEffects { $0.soundEffect(movingTo: $1) }
    }

    /// Focuses the app at `url`, loading the app list first if needed.
    public func show(itemAt url: URL) {
        viewModel.focusApp(at: url)
    }

    /// Offers to show here an app that another feature lists, such as one of the disk map.
    public var itemActions: [FeatureItemAction] {
        [
            FeatureItemAction(
                featureID: id,
                itemKind: .app,
                title: String(
                    localized: "Show in Uninstaller",
                    bundle: .module,
                    comment: "Entry of the context menu of an app listed by another feature, such as the disk map. It shows the app in the Uninstaller."
                ),
                symbolName: symbolName
            )
        ]
    }
}

public extension UninstallerModule {
    /// RocketMac's own bundle identifier, so it never offers to uninstall itself.
    static let ownBundleIdentifier = "io.github.rocketmac"

    /// Module wired to the apps of the current user, their Library and the system folders.
    static func live() -> UninstallerModule {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let systemLocations = LeftoverCatalog.systemLocations()
        let applicationFolders = [URL(filePath: "/Applications"), home.appending(path: "Applications")]
        let scanner = InstalledAppScanner(
            applicationFolders: applicationFolders,
            locator: FileSystemAppLocator(),
            infoReader: InfoPlistReader(),
            leftoverLocations: LeftoverCatalog.userLocations(home: home) + systemLocations,
            reader: LocalDirectoryReader(),
            sizer: AllocatedSizeCalculator(),
            excludedBundleIDs: [ownBundleIdentifier]
        )
        let viewModel = UninstallerViewModel(
            scanner: scanner,
            runningApps: WorkspaceRunningApps(),
            runningProcesses: UserRunningProcesses(),
            uninstaller: UninstallService(
                cleanupService: CleanupService(remover: FallbackItemRemover.trashWithFinderFallback),
                systemMover: PrivilegedTrashMover(),
                commandRunner: CommandRunner(),
                privacy: PrivacyPermissionResetter(),
                policy: SystemLeftoverPolicy(locations: systemLocations),
                bundlePolicy: AppBundlePolicy(applicationFolders: applicationFolders),
                movability: FileSystemMovabilityChecker()
            )
        )
        return UninstallerModule(viewModel: viewModel)
    }
}
