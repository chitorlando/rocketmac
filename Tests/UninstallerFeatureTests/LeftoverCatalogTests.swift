import Foundation
import Testing
import UninstallerFeature

struct LeftoverCatalogTests {
    private let home = URL(filePath: "/Users/tester")

    @Test func onlyLooksInsideTheUserLibrary() {
        let library = home.appending(path: "Library").path + "/"
        let locations = LeftoverCatalog.userLocations(home: home)

        #expect(!locations.isEmpty)
        #expect(locations.allSatisfy { $0.url.path.hasPrefix(library) })
    }

    @Test func coversEveryLeftoverKind() {
        let locations = LeftoverCatalog.userLocations(home: home) + LeftoverCatalog.systemLocations()
        #expect(Set(locations.map(\.kind)) == Set(LeftoverKind.allCases))
    }

    @Test func userLocationsNeverNeedTheAdministratorPassword() {
        #expect(LeftoverCatalog.userLocations(home: home).allSatisfy { $0.scope == .user && !$0.needsAdministrator })
    }

    @Test func systemLocationsAreInLibraryOrTheReceiptsAndNeedTheAdministratorPassword() {
        let locations = LeftoverCatalog.systemLocations()
        let paths = Set(locations.map(\.url.path))

        #expect(paths == [
            "/Library/Application Support", "/Library/Caches", "/Library/Preferences", "/Library/Logs",
            "/Library/LaunchAgents", "/Library/LaunchDaemons", "/Library/PrivilegedHelperTools",
            "/private/var/db/receipts"
        ])
        #expect(locations.allSatisfy { $0.scope == .system && $0.needsAdministrator })
        #expect(!locations.contains { $0.url.path.hasPrefix("/System") })
    }

    @Test func systemLocationsNeverMatchByNameAlone() {
        let rules = Set(LeftoverCatalog.systemLocations().flatMap(\.rules))
        #expect(rules == [.bundleID, .bundleIDPrefix, .launchJob])
    }

    @Test func onlyLaunchdFoldersMatchByTheirJob() {
        let launchd = LeftoverCatalog.systemLocations().filter { $0.rules.contains(.launchJob) }
        #expect(Set(launchd.map(\.kind)) == [.launchAgents, .launchDaemons])
    }

    @Test func matchesGroupContainersOnlyByTheirSuffix() throws {
        let groups = try #require(LeftoverCatalog.userLocations(home: home).first { $0.kind == .groupContainers })
        #expect(groups.rules == [.groupContainer])
    }
}
