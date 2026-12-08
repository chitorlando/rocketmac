import Combine
import Foundation
import RocketMacCore
import RocketMacUI
import SwiftUI

/// Entry point of the security review for the app shell.
@MainActor
public final class SecurityModule: FeatureModule {
    public let id = "security"
    public let title = String(localized: "Security", bundle: .module, comment: "Feature name in the sidebar.")
    public let symbolName = "checkmark.shield.fill"
    public let theme = FeatureTheme.security
    public let section = FeatureSection.protection

    private let viewModel: SecurityViewModel

    public init(viewModel: SecurityViewModel) {
        self.viewModel = viewModel
    }

    public func makeView() -> AnyView {
        AnyView(SecurityView(viewModel: viewModel, theme: theme))
    }

    /// The end of each review, whatever it found.
    public var soundEffects: AnyPublisher<SoundEffect, Never> {
        viewModel.$phase.soundEffects { $0.soundEffect(movingTo: $1) }
    }
}

public extension SecurityModule {
    /// Module that reads this Mac's real settings, apps, launchd folders and privacy databases.
    ///
    /// The copy of RocketMac that runs the review is left out of the apps it checks. It's
    /// distributed with a self-signed certificate, without Apple's notarization, so it would
    /// always come up as an unverified developer, about which nothing can be done from here.
    /// Any other copy of RocketMac is checked like every app.
    static func live() -> SecurityModule {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let reader = LocalDirectoryReader()
        let inspector = SecurityFrameworkSignatureInspector()
        let appLocator = LaunchServicesAppLocator()
        let reviewer = SecurityReviewer(
            protections: ProtectionReader(),
            appFinder: ApplicationFolderAppFinder(
                folders: [URL(filePath: "/Applications"), home.appending(path: "Applications")],
                reader: reader,
                excluding: [Bundle.main.bundleURL]
            ),
            signatureChecker: AppSignatureChecker(inspector: inspector, gatekeeper: SystemPolicyGatekeeper()),
            persistence: PersistenceScanner(
                folders: LaunchFolder.standard(home: home),
                reader: reader,
                attributor: LoginItemAttributor(appLocator: appLocator, reader: reader),
                inspector: inspector
            ),
            permissions: PermissionsReviewer(
                databases: PermissionsReviewer.standardDatabases(home: home),
                reader: TCCDatabaseReader(),
                appLocator: appLocator,
                files: reader,
                inspector: inspector
            )
        )
        return SecurityModule(viewModel: SecurityViewModel(reviewer: reviewer))
    }
}
