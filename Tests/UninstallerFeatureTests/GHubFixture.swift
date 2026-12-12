import Foundation
import RocketMacCore
import UninstallerFeature

/// The Mac of RocketMac's owner after Logitech G HUB was installed, as an in-memory file tree:
/// the app, its vendor folders in `/Library/Application Support` and in the user's Library,
/// its launchd agent and daemon, and installer receipts, among files of other apps.
struct GHubFixture {
    let home = URL(filePath: "/Volumes/Data/Users/owner")
    let library = URL(filePath: "/Library")
    let receipts = URL(filePath: "/private/var/db/receipts")

    let ghub = AppBundleInfo(
        url: URL(filePath: "/Applications/lghub.app"),
        bundleID: "com.logi.ghub",
        name: "lghub",
        alternateNames: ["LGHUB"],
        executableName: "lghub",
        developerName: "Logitech"
    )
    /// Another Logitech app, which shares the vendor folders when installed.
    let options = AppBundleInfo(
        url: URL(filePath: "/Applications/logioptionsplus.app"),
        bundleID: "com.logi.optionsplus",
        name: "logioptionsplus",
        executableName: "logioptionsplus",
        developerName: "Logitech"
    )
    let unrelated = AppBundleInfo(url: URL(filePath: "/Applications/Notes.app"), bundleID: "com.example.notes", name: "Notes")

    var systemSupport: URL { library.appending(path: "Application Support") }
    var logiFolder: URL { systemSupport.appending(path: "Logi") }
    var lghubDepots: URL { logiFolder.appending(path: "LGHUB") }
    var machineIdentifier: URL { logiFolder.appending(path: "machine_identifier") }
    var optionsFolder: URL { logiFolder.appending(path: "LogiOptionsPlus") }
    var appleFolder: URL { systemSupport.appending(path: "Apple") }
    var launchAgents: URL { library.appending(path: "LaunchAgents") }
    var agentPlist: URL { launchAgents.appending(path: "com.logi.ghub.plist") }
    var launchDaemons: URL { library.appending(path: "LaunchDaemons") }
    var updaterPlist: URL { launchDaemons.appending(path: "com.logi.ghub.updater.plist") }
    var otherDaemon: URL { launchDaemons.appending(path: "com.example.daemon.plist") }
    var receiptBOM: URL { receipts.appending(path: "com.logi.ghub.pkg.bom") }
    var receiptPlist: URL { receipts.appending(path: "com.logi.ghub.pkg.plist") }
    var otherReceipt: URL { receipts.appending(path: "com.apple.pkg.Safari.bom") }
    var userSupport: URL { home.appending(path: "Library/Application Support") }
    var sharedFolder: URL { userSupport.appending(path: ".logishrd") }
    var analytics: URL { sharedFolder.appending(path: "LGHUB") }
    var userNotes: URL { userSupport.appending(path: "Notes") }

    var agentJob: LaunchJobDefinition {
        LaunchJobDefinition(
            label: "com.logi.ghub",
            programPath: "/Applications/lghub.app/Contents/MacOS/lghub_system_tray",
            runsAtLoad: true,
            keepsAlive: true,
            isDisabled: false
        )
    }

    var updaterJob: LaunchJobDefinition {
        LaunchJobDefinition(
            label: "com.logi.ghub.updater",
            programPath: lghubDepots.appending(path: "lghub_updater.app/Contents/MacOS/lghub_updater").path,
            runsAtLoad: true,
            keepsAlive: true,
            isDisabled: false
        )
    }

    var locations: [LeftoverLocation] {
        LeftoverCatalog.userLocations(home: home) + LeftoverCatalog.systemLocations(library: library, receipts: receipts)
    }

    /// The file tree, with Logi Options+ files in the vendor folder when it is installed.
    func tree(withOptions: Bool = false) -> [URL: [URL]] {
        [
            systemSupport: [logiFolder, appleFolder],
            logiFolder: [lghubDepots, machineIdentifier] + (withOptions ? [optionsFolder] : []),
            lghubDepots: [lghubDepots.appending(path: "depots")],
            appleFolder: [appleFolder.appending(path: "Notes")],
            launchAgents: [agentPlist],
            launchDaemons: [updaterPlist, otherDaemon],
            receipts: [receiptBOM, receiptPlist, otherReceipt],
            userSupport: [sharedFolder, userNotes],
            sharedFolder: [analytics],
            analytics: [analytics.appending(path: "analytics")]
        ]
    }

    var launchJobs: FakeLaunchJobReader {
        FakeLaunchJobReader(jobs: [
            agentPlist: agentJob,
            updaterPlist: updaterJob,
            otherDaemon: LaunchJobDefinition(
                label: "com.example.daemon",
                programPath: "/usr/local/bin/daemon",
                runsAtLoad: true,
                keepsAlive: false,
                isDisabled: false
            )
        ])
    }

    func scanner(withOptions: Bool = false) -> InstalledAppScanner {
        let apps = [ghub, unrelated] + (withOptions ? [options] : [])
        return InstalledAppScanner(
            applicationFolders: [URL(filePath: "/Applications")],
            locator: FakeAppLocator(apps: apps.map(\.url)),
            infoReader: FakeAppInfoReader(infos: Dictionary(uniqueKeysWithValues: apps.map { ($0.url, $0) })),
            leftoverLocations: locations,
            reader: FakeDirectoryReader(tree: tree(withOptions: withOptions)),
            sizer: FakeSizeCalculator(sizes: [lghubDepots: 1_200_000_000, logiFolder: 1_200_000_100]),
            launchJobReader: launchJobs
        )
    }

    /// G HUB as the scanner finds it.
    func scannedGHub(withOptions: Bool = false) async -> InstalledApp? {
        for await case let .analyzed(app) in scanner(withOptions: withOptions).scan() where app.id == ghub.id {
            return app
        }
        return nil
    }
}
