import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

struct InstalledAppScannerTests {
    private let caches = LeftoverLocation(
        url: URL(filePath: "/home/Library/Caches"),
        kind: .caches,
        rules: [.bundleID, .bundleIDPrefix, .appName]
    )
    private let alpha = AppBundleInfo(url: URL(filePath: "/Applications/Alpha.app"), bundleID: "com.example.alpha", name: "Alpha")
    private let beta = AppBundleInfo(url: URL(filePath: "/Applications/Beta.app"), bundleID: "com.example.beta", name: "Beta")
    private let rocketMac = AppBundleInfo(url: URL(filePath: "/Applications/RocketMac.app"), bundleID: "io.github.rocketmac", name: "RocketMac")
    private let unreadable = URL(filePath: "/Applications/Broken.app")
    /// An app outside the application folders.
    private let gamma = AppBundleInfo(url: URL(filePath: "/home/Downloads/Gamma.app"), bundleID: "com.example.gamma", name: "Gamma")

    private func cache(_ name: String) -> URL { caches.url.appending(path: name) }

    private func makeScanner() -> InstalledAppScanner {
        let apps = [alpha, beta, rocketMac]
        let cacheItems = [cache("com.example.alpha"), cache("Alpha"), cache("com.example.beta.helper"), cache("RocketMac"), cache("Unrelated")]
        return InstalledAppScanner(
            applicationFolders: [URL(filePath: "/Applications")],
            locator: FakeAppLocator(apps: apps.map(\.url) + [unreadable], appsElsewhere: [gamma.url]),
            infoReader: FakeAppInfoReader(infos: Dictionary(uniqueKeysWithValues: (apps + [gamma]).map { ($0.url, $0) })),
            leftoverLocations: [caches],
            reader: FakeDirectoryReader(tree: [caches.url: cacheItems]),
            sizer: FakeSizeCalculator(sizes: [
                alpha.url: 1_000,
                beta.url: 2_000,
                cache("com.example.alpha"): 10,
                cache("Alpha"): 30,
                cache("com.example.beta.helper"): 50
            ]),
            excludedBundleIDs: ["io.github.rocketmac"]
        )
    }

    private func collectEvents(including otherApps: [URL] = []) async -> [AppScanEvent] {
        var events: [AppScanEvent] = []
        for await event in makeScanner().scan(including: otherApps) {
            events.append(event)
        }
        return events
    }

    private func analyzedApps(in events: [AppScanEvent]) -> [AppBundleInfo.ID: InstalledApp] {
        var apps: [AppBundleInfo.ID: InstalledApp] = [:]
        for case let .analyzed(app) in events {
            apps[app.id] = app
        }
        return apps
    }

    @Test func reportsDiscoveryFirstAndThenEachApp() async {
        let events = await collectEvents()

        #expect(events.count == 3)
        #expect(events.first == .discovered(count: 2))
    }

    @Test func skipsExcludedAndUnreadableApps() async {
        let apps = analyzedApps(in: await collectEvents())

        #expect(Set(apps.keys) == [alpha.id, beta.id])
    }

    @Test func attachesLeftoversSortedBySize() async throws {
        let apps = analyzedApps(in: await collectEvents())
        let scannedAlpha = try #require(apps[alpha.id])
        let scannedBeta = try #require(apps[beta.id])

        #expect(scannedAlpha.leftovers.map(\.item.name) == ["Alpha", "com.example.alpha"])
        #expect(scannedAlpha.leftovers.allSatisfy { $0.kind == .caches })
        #expect(scannedAlpha.totalSize == 1_040)
        #expect(scannedBeta.allItems.map(\.name) == ["Beta.app", "com.example.beta.helper"])
        #expect(scannedBeta.totalSize == 2_050)
    }

    @Test func analyzesAnAppFromElsewhereWhenAsked() async {
        let events = await collectEvents(including: [gamma.url])

        #expect(events.first == .discovered(count: 3))
        #expect(Set(analyzedApps(in: events).keys) == [alpha.id, beta.id, gamma.id])
    }

    @Test func ignoresOtherAppsThatAreNotThere() async {
        let events = await collectEvents(including: [URL(filePath: "/home/Downloads/Gone.app")])

        #expect(Set(analyzedApps(in: events).keys) == [alpha.id, beta.id])
    }

    @Test func canAnalyzeAnAppWhereverItIs() {
        let scanner = makeScanner()

        #expect(scanner.canAnalyze(appAt: alpha.url))
        #expect(scanner.canAnalyze(appAt: gamma.url))
    }

    @Test func cannotAnalyzeAnAppThatIsMissingUnreadableOrExcluded() {
        let scanner = makeScanner()

        #expect(!scanner.canAnalyze(appAt: URL(filePath: "/home/Downloads/Gone.app")))
        #expect(!scanner.canAnalyze(appAt: unreadable))
        #expect(!scanner.canAnalyze(appAt: rocketMac.url))
    }

    @Test func listsOnceAnAppOfTheApplicationFoldersAskedForAgain() async {
        let events = await collectEvents(including: [alpha.url])

        #expect(events.first == .discovered(count: 2))
        #expect(events.count == 3)
    }

    @Test func marksSystemLeftoversAndKeepsTheLabelOfTheirJobs() async throws {
        let daemons = LeftoverLocation(url: URL(filePath: "/Library/LaunchDaemons"), kind: .launchDaemons, rules: [.bundleID, .launchJob], scope: .system)
        let plist = daemons.url.appending(path: "updater.plist")
        let job = LaunchJobDefinition(
            label: "com.example.updater",
            programPath: alpha.url.appending(path: "Contents/MacOS/updater").path,
            runsAtLoad: true,
            keepsAlive: false,
            isDisabled: false
        )
        let scanner = InstalledAppScanner(
            applicationFolders: [URL(filePath: "/Applications")],
            locator: FakeAppLocator(apps: [alpha.url]),
            infoReader: FakeAppInfoReader(infos: [alpha.url: alpha]),
            leftoverLocations: [caches, daemons],
            reader: FakeDirectoryReader(tree: [caches.url: [cache("Alpha")], daemons.url: [plist]]),
            sizer: FakeSizeCalculator(sizes: [:]),
            launchJobReader: FakeLaunchJobReader(jobs: [plist: job])
        )

        var apps: [InstalledApp] = []
        for await case let .analyzed(app) in scanner.scan() {
            apps.append(app)
        }

        let leftovers = try #require(apps.first?.leftovers)
        let daemon = try #require(leftovers.first { $0.kind == .launchDaemons })
        let ownCache = try #require(leftovers.first { $0.kind == .caches })
        #expect(daemon.item.url == plist)
        #expect(daemon.needsAdministrator)
        #expect(daemon.launchJobLabel == "com.example.updater")
        #expect(!ownCache.needsAdministrator)
        #expect(ownCache.launchJobLabel == nil)
    }
}
