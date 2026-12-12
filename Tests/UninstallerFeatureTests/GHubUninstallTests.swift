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

    @Test func selectsTheAppAndEveryLeftoverByDefault() async throws {
        let (app, _) = try await plan()

        #expect(Set(AppSelectionRule(shared: .none).automaticItems(of: app)) == Set(app.allItems))
    }

    @Test func sortsTheItemsByWhoCanRemoveThem() async throws {
        let (_, plan) = try await plan()

        #expect(Set(plan.userItems.map(\.url)) == [fixture.ghub.url, fixture.sharedFolder])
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
        #expect(Set(remover.removed) == [fixture.ghub.url, fixture.sharedFolder])
        #expect(report.removedCount == 7)
        #expect(report.failures.isEmpty)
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

        #expect(Set(report.failures.map(\.item.url)) == Set(plan.systemLeftovers.map(\.item.url)))
        #expect(report.failures.allSatisfy { $0.kind == .authorizationCancelled })
        #expect(Set(remover.removed) == [fixture.ghub.url, fixture.sharedFolder])
        #expect(report.removedCount == 2)
    }

    @Test func movesOnlyTheGHubFolderWhenAnotherLogitechAppIsInstalled() async throws {
        let (_, plan) = try await plan(withOptions: true)
        let uninstaller = TestUninstaller(remover: RecordingRemover())

        _ = await uninstaller.service.uninstall(plan)

        let lines = await uninstaller.privileged.commandLines
        #expect(lines.contains("/bin/mv '/Library/Application Support/Logi/LGHUB' \(trash)/LGHUB"))
        #expect(!lines.contains { $0.contains("machine_identifier") })
    }
}
