import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

struct UninstallServiceTests {
    private let home = URL(filePath: "/Users/tester")

    private func leftover(_ path: String, _ kind: LeftoverKind, admin: Bool = false, label: String? = nil) -> Leftover {
        Leftover(item: CleanableItem(url: URL(filePath: path), size: 1), kind: kind, needsAdministrator: admin, launchJobLabel: label)
    }

    @Test func unloadsTheUserAgentsAsTheUserBeforeMovingThem() async {
        let agent = leftover("/Users/tester/Library/LaunchAgents/com.foo.agent.plist", .launchAgents, label: "com.foo.agent")
        let remover = RecordingRemover()
        let uninstaller = TestUninstaller(remover: remover, commands: SpyCommandRunner(failing: ["/bin/launchctl"]))

        let report = await uninstaller.service.uninstall(UninstallPlan(userItems: [agent.item], userLaunchJobs: [agent]))

        #expect(await uninstaller.commands.commandLines == ["/bin/launchctl bootout gui/501/com.foo.agent"])
        #expect(remover.removed == [agent.item.url])
        #expect(report.cleanup.removedCount == 1)
        #expect(await uninstaller.privileged.batches.isEmpty)
    }

    @Test func neverMovesAnythingOutsideTheSystemFoldersWithThePassword() async {
        let outside = [
            leftover("/System/Library/LaunchDaemons/com.apple.foo.plist", .launchDaemons, admin: true, label: "com.apple.foo"),
            leftover("/Users/other/Library/Caches/com.foo", .caches, admin: true),
            leftover("/Library", .applicationSupport, admin: true),
            leftover("/Library/Application Support", .applicationSupport, admin: true),
            leftover("/Library/Application Support/../../etc", .applicationSupport, admin: true)
        ]
        let uninstaller = TestUninstaller(remover: RecordingRemover())

        let report = await uninstaller.service.uninstall(UninstallPlan(userItems: [], systemLeftovers: outside))

        #expect(report.cleanup.failures.count == outside.count)
        #expect(report.cleanup.removedCount == 0)
        #expect(await uninstaller.privileged.batches.isEmpty)
    }

    @Test func movesNothingWhenThePlanIsEmpty() async {
        let uninstaller = TestUninstaller(remover: RecordingRemover())

        let report = await uninstaller.service.uninstall(UninstallPlan(userItems: []))

        #expect(report == UninstallReport())
        #expect(await uninstaller.privileged.batches.isEmpty)
        #expect(await uninstaller.commands.commandLines.isEmpty)
    }
}

struct AdministratorBundleTests {
    private func plan(for url: URL) -> UninstallPlan {
        let bundle = CleanableItem(url: url, size: 1)
        return UninstallPlan(userItems: [bundle], appBundles: [bundle])
    }

    @Test func movesAnAppTheUserCanMoveAsTheUser() async {
        let url = URL(filePath: "/Applications/Notes.app")
        let remover = RecordingRemover()
        let uninstaller = TestUninstaller(remover: remover)

        let report = await uninstaller.service.uninstall(plan(for: url))

        #expect(remover.removed == [url])
        #expect(report.cleanup.removedCount == 1)
        #expect(await uninstaller.privileged.batches.isEmpty)
    }

    @Test func leavesAppsOutsideTheApplicationFoldersToTheUsualRemover() async {
        let outside = [
            URL(filePath: "/System/Applications/Chess.app"),
            URL(filePath: "/Users/tester/Downloads/Tool.app"),
            URL(filePath: "/Applications/Host.app/Contents/Helpers/Helper.app"),
            URL(filePath: "/Applications/../Library/Tool.app")
        ]
        for url in outside {
            let remover = RecordingRemover()
            let uninstaller = TestUninstaller(remover: remover, movability: FakeMovability(immovable: [url]))

            _ = await uninstaller.service.uninstall(plan(for: url))

            #expect(remover.removed == [url])
            #expect(await uninstaller.privileged.batches.isEmpty)
            #expect(uninstaller.service.administratorItemCount(in: plan(for: url)) == 0)
        }
    }

    @Test func neverMovesALeftoverAsAnAppBundle() async {
        let cache = CleanableItem(url: URL(filePath: "/Applications/Cache.app"), size: 1)
        let remover = RecordingRemover()
        let uninstaller = TestUninstaller(remover: remover, movability: FakeMovability(immovable: [cache.url]))

        _ = await uninstaller.service.uninstall(UninstallPlan(userItems: [cache]))

        #expect(remover.removed == [cache.url])
        #expect(await uninstaller.privileged.batches.isEmpty)
    }
}

struct AppBundlePolicyTests {
    private let policy = AppBundlePolicy(applicationFolders: [URL(filePath: "/Applications"), URL(filePath: "/Users/tester/Applications")])

    @Test func allowsAppsInTheApplicationFolders() {
        #expect(policy.allows(URL(filePath: "/Applications/lghub.app")))
        #expect(policy.allows(URL(filePath: "/Applications/Utilities/Tool.app")))
        #expect(policy.allows(URL(filePath: "/Users/tester/Applications/Tool.app")))
    }

    @Test func refusesEverythingElse() {
        #expect(!policy.allows(URL(filePath: "/Applications")))
        #expect(!policy.allows(URL(filePath: "/Applications/Folder")))
        #expect(!policy.allows(URL(filePath: "/System/Applications/Chess.app")))
        #expect(!policy.allows(URL(filePath: "/Applications/Host.app/Contents/MacOS/Agent.app")))
        #expect(!policy.allows(URL(filePath: "/Library/Tool.app")))
        #expect(!policy.allows(URL(filePath: "/Users/other/Applications/Tool.app")))
    }
}

struct FileSystemMovabilityCheckerTests {
    @Test func tellsWhetherTheUserCanMoveAnAppBundle() throws {
        let folder = try TemporaryFolder()
        defer { folder.remove() }
        let movable = try folder.makeFolder("Movable.app")
        let locked = try folder.makeFolder("Locked.app")
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: locked.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: locked.path) }

        #expect(FileSystemMovabilityChecker().userCanMove(movable))
        #expect(!FileSystemMovabilityChecker().userCanMove(locked))
        #expect(!FileSystemMovabilityChecker().userCanMove(folder.root.appending(path: "Missing.app")))
    }
}

struct SystemLeftoverPolicyTests {
    private let policy = SystemLeftoverPolicy(locations: LeftoverCatalog.systemLocations())

    @Test func allowsItemsInsideTheSystemLocations() {
        #expect(policy.allows(URL(filePath: "/Library/Application Support/Logi")))
        #expect(policy.allows(URL(filePath: "/Library/Application Support/Logi/LGHUB")))
        #expect(policy.allows(URL(filePath: "/private/var/db/receipts/com.logi.ghub.pkg.bom")))
    }

    @Test func refusesTheLocationsThemselvesAndAnythingElse() {
        #expect(!policy.allows(URL(filePath: "/Library/LaunchDaemons")))
        #expect(!policy.allows(URL(filePath: "/Library/Fonts/Foo.ttf")))
        #expect(!policy.allows(URL(filePath: "/System/Library/LaunchDaemons/com.apple.foo.plist")))
        #expect(!policy.allows(URL(filePath: "/Library/Caches/../Keychains/System.keychain")))
    }
}

struct UninstallPlanTests {
    @Test func sortsTheSelectionByWhoCanRemoveIt() {
        let info = AppBundleInfo(url: URL(filePath: "/Applications/Foo.app"), bundleID: "com.foo", name: "Foo")
        let cache = Leftover(item: CleanableItem(url: URL(filePath: "/Users/t/Library/Caches/com.foo"), size: 1), kind: .caches)
        let agent = Leftover(item: CleanableItem(url: URL(filePath: "/Users/t/Library/LaunchAgents/com.foo.plist"), size: 1), kind: .launchAgents, launchJobLabel: "com.foo")
        let daemon = Leftover(
            item: CleanableItem(url: URL(filePath: "/Library/LaunchDaemons/com.foo.plist"), size: 1),
            kind: .launchDaemons,
            needsAdministrator: true,
            launchJobLabel: "com.foo"
        )
        let app = InstalledApp(info: info, bundle: CleanableItem(url: info.url, size: 1), leftovers: [cache, agent, daemon])

        let plan = UninstallPlan(items: [app.bundle, cache.item, agent.item, daemon.item], of: [app])

        #expect(plan.userItems == [app.bundle, cache.item, agent.item])
        #expect(plan.userLaunchJobs == [agent])
        #expect(plan.systemLeftovers == [daemon])
    }
}
