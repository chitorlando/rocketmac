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
