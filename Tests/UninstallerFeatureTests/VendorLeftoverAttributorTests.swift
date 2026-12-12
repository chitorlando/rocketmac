import Foundation
import Testing
import UninstallerFeature

struct VendorLeftoverAttributorTests {
    private let support = LeftoverLocation(
        url: URL(filePath: "/Library/Application Support"),
        kind: .applicationSupport,
        rules: [.bundleID],
        scope: .system,
        searchesVendorFolders: true
    )
    private let studio = AppBundleInfo(url: URL(filePath: "/Applications/Studio.app"), bundleID: "com.acme.studio", name: "Studio", executableName: "studiod")
    private let player = AppBundleInfo(url: URL(filePath: "/Applications/Player.app"), bundleID: "com.acme.player", name: "Player")

    private func folder(_ children: String...) -> VendorFolder {
        let url = support.url.appending(path: "Acme")
        return VendorFolder(url: url, location: support, children: children.map { url.appending(path: $0) })
    }

    private func offered(_ folder: VendorFolder, apps: [AppBundleInfo], for app: AppBundleInfo) -> [String] {
        (VendorLeftoverAttributor().attribute([folder], to: apps)[app.id] ?? []).map(\.url.lastPathComponent)
    }

    @Test func offersTheWholeFolderWhenEverythingInItIsTheApps() {
        let acme = folder("Studio", "studiod", "com.acme.studio.plist", ".DS_Store")

        #expect(offered(acme, apps: [studio, player], for: studio) == ["Acme"])
    }

    @Test func offersOnlyTheAppsItemsWhenTheFolderHoldsOthers() {
        let acme = folder("Studio", "Unknown")

        #expect(offered(acme, apps: [studio], for: studio) == ["Studio"])
    }

    @Test func offersTheFolderWithSharedVendorFilesOnlyWhenNoOtherVendorAppIsInstalled() {
        let acme = folder("Studio", "machine_identifier")

        #expect(offered(acme, apps: [studio], for: studio) == ["Acme"])
        #expect(offered(acme, apps: [studio, player], for: studio) == ["Studio"])
    }

    @Test func givesEachAppOnlyItsOwnItems() {
        let acme = folder("Studio", "Player", "machine_identifier")

        #expect(offered(acme, apps: [studio, player], for: studio) == ["Studio"])
        #expect(offered(acme, apps: [studio, player], for: player) == ["Player"])
    }

    @Test func offersNothingWhenNoItemIsTheApps() {
        #expect(offered(folder("machine_identifier", "Other"), apps: [studio], for: studio).isEmpty)
    }

    @Test func keepsTheLocationAndHowSureTheMatchIs() throws {
        let candidates = VendorLeftoverAttributor().attribute([folder("Studio")], to: [studio])[studio.id] ?? []

        let candidate = try #require(candidates.first)
        #expect(candidate.location == support)
        #expect(candidate.confidence == .clear)
    }

    @Test func folderRecognizedByTheDeveloperNameIsOnlyAPossibleMatch() throws {
        let app = AppBundleInfo(url: URL(filePath: "/Applications/Tool.app"), bundleID: "com.tool.app", name: "Tool", developerName: "Acme")
        let candidates = VendorLeftoverAttributor().attribute([folder("Tool")], to: [app])[app.id] ?? []

        #expect(try #require(candidates.first).confidence == .possible)
    }
}
