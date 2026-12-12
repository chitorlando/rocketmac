import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

/// Uninstalls Logitech G HUB from the owner's Mac, with every system tool replaced.
struct GHubUninstallTests {
    private let fixture = GHubFixture()
    private let trash = "/System/Volumes/Data/.Trashes/501"

    private func plan(withOptions: Bool = false) async throws -> (InstalledApp, UninstallPlan) {
        let app = try #require(await fixture.scannedGHub(withOptions: withOptions))
        let items = AppSelectionRule(shared: .none).automaticItems(of: app)
        return (app, UninstallPlan(items: items, of: [app]))
    }

    @Test func selectsTheAppAndEveryLeftoverButTheUsersVendorFolderByDefault() async throws {
        let (app, _) = try await plan()

        let expected = Set(app.allItems.map(\.url)).subtracting([fixture.sharedFolder])
        #expect(Set(AppSelectionRule(shared: .none).automaticItems(of: app).map(\.url)) == expected)
    }

    @Test func movesTheUsersVendorFolderAsTheUserWhenSelectedByHand() async throws {
        let app = try #require(await fixture.scannedGHub())

        let plan = UninstallPlan(items: app.allItems, of: [app])

        #expect(Set(plan.userItems.map(\.url)) == [fixture.ghub.url, fixture.sharedFolder])
    }

    @Test func sortsTheItemsByWhoCanRemoveThem() async throws {
        let (_, plan) = try await plan()

        #expect(plan.userItems.map(\.url) == [fixture.ghub.url])
        #expect(Set(plan.systemLeftovers.map(\.item.url)) == [
            fixture.logiFolder, fixture.agentPlist, fixture.updaterPlist, fixture.receiptBOM, fixture.receiptPlist
        ])
        #expect(plan.userLaunchJobs.isEmpty)
    }

    @Test func unloadsTheJobsAndMovesTheSystemLeftoversInOneBatch() async throws {
        let (_, plan) = try await plan()
        let remover = RecordingRemover()
        let uninstaller = TestUninstaller(remover: remover)

        let report = await uninstaller.service.uninstall(plan)

        let batches = await uninstaller.privileged.batches
        #expect(batches.count == 1)
        let lines = await uninstaller.privileged.commandLines
        #expect(lines.prefix(2).sorted() == [
            "/bin/launchctl bootout gui/501/com.logi.ghub",
            "/bin/launchctl bootout system/com.logi.ghub.updater"
        ])
        #expect(lines.contains("/bin/mv '/Library/Application Support/Logi' \(trash)/Logi"))
        #expect(lines.contains("/bin/mv /Library/LaunchDaemons/com.logi.ghub.updater.plist \(trash)/com.logi.ghub.updater.plist"))
        #expect(lines.contains("/bin/mv /Library/LaunchAgents/com.logi.ghub.plist \(trash)/com.logi.ghub.plist"))
        #expect(lines.contains("/bin/mv /private/var/db/receipts/com.logi.ghub.pkg.bom \(trash)/com.logi.ghub.pkg.bom"))
        #expect(lines.contains("/bin/mv /private/var/db/receipts/com.logi.ghub.pkg.plist \(trash)/com.logi.ghub.pkg.plist"))
        #expect(lines.last?.hasPrefix("/usr/sbin/chown -R -P 501:20 \(trash)/") == true)
        #expect(!lines.contains { $0.hasPrefix("/bin/rm") })
        #expect(remover.removed == [fixture.ghub.url])
        #expect(report.cleanup.removedCount == 6)
        #expect(report.cleanup.failures.isEmpty)
        #expect(await uninstaller.commands.commandLines.isEmpty)
    }

    @Test func keepsTheSystemLeftoversWhenThePasswordPromptIsDismissed() async throws {
        let (_, plan) = try await plan()
        let remover = RecordingRemover()
        let uninstaller = TestUninstaller(
            remover: remover,
            privileged: SpyPrivilegedCommandRunner(throwing: PrivilegedCommandError.authorizationCancelled)
        )

        let report = await uninstaller.service.uninstall(plan)

        #expect(Set(report.cleanup.failures.map(\.item.url)) == Set(plan.systemLeftovers.map(\.item.url)))
        #expect(report.cleanup.failures.allSatisfy { $0.kind == .authorizationCancelled })
        #expect(remover.removed == [fixture.ghub.url])
        #expect(report.cleanup.removedCount == 1)
    }

    @Test func movesOnlyTheGHubFolderWhenAnotherLogitechAppIsInstalled() async throws {
        let (_, plan) = try await plan(withOptions: true)
        let uninstaller = TestUninstaller(remover: RecordingRemover())

        _ = await uninstaller.service.uninstall(plan)

        let lines = await uninstaller.privileged.commandLines
        #expect(lines.contains("/bin/mv '/Library/Application Support/Logi/LGHUB' \(trash)/LGHUB"))
        #expect(!lines.contains { $0.contains("machine_identifier") })
    }

    @Test func removesGHubAndItsAgentFromPrivacyAndSecurityBeforeMovingTheApp() async throws {
        let app = try #require(await fixture.scannedGHub())
        let items = AppSelectionRule(shared: .none).automaticItems(of: app)
        let plan = UninstallPlan(items: items, of: [app], privacyResets: [app.info])
        let agent = fixture.ghub.url.appending(path: "Contents/MacOS/lghub_agent.app")
        let commands = SpyCommandRunner()
        let remover = CommandOrderRemover(commands: commands)
        let uninstaller = TestUninstaller(
            remover: remover,
            commands: commands,
            bundles: FakeDirectoryReader(tree: [fixture.ghub.url.appending(path: "Contents/MacOS"): [agent]]),
            helperInfos: FakeAppInfoReader(infos: [agent: AppBundleInfo(url: agent, bundleID: "com.logi.ghub.agent", name: "lghub_agent")])
        )

        let report = await uninstaller.service.uninstall(plan)

        #expect(remover.commandsRun(before: fixture.ghub.url) == [
            "/usr/bin/tccutil reset All com.logi.ghub",
            "/usr/bin/tccutil reset All com.logi.ghub.agent"
        ])
        #expect(report.unresetPrivacyAppNames.isEmpty)
    }

    @Test func reportsGHubWhenItsPermissionsCannotBeReset() async throws {
        let app = try #require(await fixture.scannedGHub())
        let plan = UninstallPlan(items: [app.bundle], of: [app], privacyResets: [app.info])
        let uninstaller = TestUninstaller(remover: RecordingRemover(), commands: SpyCommandRunner(failing: ["/usr/bin/tccutil"]))

        let report = await uninstaller.service.uninstall(plan)

        #expect(report.unresetPrivacyAppNames == ["lghub"])
        #expect(report.cleanup.removedCount == 1)
    }
}
