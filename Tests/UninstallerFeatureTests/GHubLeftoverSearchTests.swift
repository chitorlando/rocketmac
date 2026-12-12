import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

/// Reproduces what Logitech G HUB left behind on the owner's Mac.
struct GHubLeftoverSearchTests {
    private let fixture = GHubFixture()

    private func leftover(_ app: InstalledApp, at url: URL) -> Leftover? {
        app.leftovers.first { $0.item.url == url }
    }

    @Test func findsEveryLeftoverOfGHub() async throws {
        let app = try #require(await fixture.scannedGHub())

        #expect(Set(app.leftovers.map(\.item.url)) == [
            fixture.logiFolder,
            fixture.agentPlist,
            fixture.updaterPlist,
            fixture.receiptBOM,
            fixture.receiptPlist,
            fixture.sharedFolder
        ])
    }

    @Test func selectsTheSystemVendorFolderButOnlyListsTheUsersOne() async throws {
        let app = try #require(await fixture.scannedGHub())

        #expect(leftover(app, at: fixture.logiFolder)?.confidence == .clear)
        #expect(leftover(app, at: fixture.sharedFolder)?.confidence == .possible)
        #expect(app.leftovers.filter { $0.item.url != fixture.sharedFolder }.allSatisfy { $0.confidence == .clear })
    }

    @Test func marksTheSystemLeftoversAsNeedingThePassword() async throws {
        let app = try #require(await fixture.scannedGHub())

        let system = Set(app.leftovers.filter(\.needsAdministrator).map(\.item.url))
        #expect(system == [fixture.logiFolder, fixture.agentPlist, fixture.updaterPlist, fixture.receiptBOM, fixture.receiptPlist])
        #expect(leftover(app, at: fixture.sharedFolder)?.needsAdministrator == false)
    }

    @Test func keepsTheLabelsOfTheLaunchdJobs() async throws {
        let app = try #require(await fixture.scannedGHub())

        #expect(leftover(app, at: fixture.agentPlist)?.kind == .launchAgents)
        #expect(leftover(app, at: fixture.agentPlist)?.launchJobLabel == "com.logi.ghub")
        #expect(leftover(app, at: fixture.updaterPlist)?.kind == .launchDaemons)
        #expect(leftover(app, at: fixture.updaterPlist)?.launchJobLabel == "com.logi.ghub.updater")
    }

    @Test func offersOnlyTheGHubFolderWhenAnotherLogitechAppIsInstalled() async throws {
        let app = try #require(await fixture.scannedGHub(withOptions: true))

        #expect(leftover(app, at: fixture.lghubDepots) != nil)
        #expect(leftover(app, at: fixture.logiFolder) == nil)
        #expect(leftover(app, at: fixture.machineIdentifier) == nil)
        #expect(leftover(app, at: fixture.optionsFolder) == nil)
    }

    @Test func neverOffersFilesOfOtherVendors() async throws {
        let app = try #require(await fixture.scannedGHub())
        let others = [fixture.appleFolder, fixture.otherDaemon, fixture.otherReceipt, fixture.userNotes]

        #expect(!app.leftovers.contains { others.contains($0.item.url) })
    }
}
