import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

struct AppItemSectionTests {
    private func leftover(_ name: String, _ kind: LeftoverKind) -> Leftover {
        Leftover(item: CleanableItem(url: URL(filePath: "/home/Library/\(name)"), size: 10), kind: kind)
    }

    @Test func startsWithTheBundleAndGroupsLeftoversByKind() {
        let info = AppBundleInfo(url: URL(filePath: "/Applications/Foo.app"), bundleID: "com.foo", name: "Foo")
        let app = InstalledApp(
            info: info,
            bundle: CleanableItem(url: info.url, size: 100),
            leftovers: [
                leftover("Logs/Foo", .logs),
                leftover("Caches/com.foo", .caches),
                leftover("Caches/Foo", .caches)
            ]
        )

        let sections = AppItemSection.sections(of: app)

        #expect(sections.map(\.category) == [.application, .leftover(.caches), .leftover(.logs)])
        #expect(sections[0].items == [app.bundle])
        #expect(sections[1].items.map(\.name) == ["com.foo", "Foo"])
        #expect(sections[1].totalSize == 20)
    }

    @Test func appsWithoutLeftoversOnlyHaveTheApplicationSection() {
        let info = AppBundleInfo(url: URL(filePath: "/Applications/Bar.app"), bundleID: "com.bar", name: "Bar")
        let app = InstalledApp(info: info, bundle: CleanableItem(url: info.url, size: 5), leftovers: [])

        #expect(AppItemSection.sections(of: app).map(\.category) == [.application])
    }
}

struct AppItemSectionConfidenceTests {
    @Test func flagsTheItemsThatOnlyPossiblyBelongToTheApp() throws {
        let info = AppBundleInfo(url: URL(filePath: "/Applications/Tool.app"), bundleID: "com.tool.app", name: "Tool")
        let possible = Leftover(
            item: CleanableItem(url: URL(filePath: "/home/Library/Application Support/Acme/Tool"), size: 1),
            kind: .applicationSupport,
            confidence: .possible
        )
        let app = InstalledApp(info: info, bundle: CleanableItem(url: info.url, size: 1), leftovers: [possible])

        let support = try #require(AppItemSection.sections(of: app).last)

        #expect(support.possibleMatchIDs == [possible.id])
    }
}

struct AppItemSectionSystemTests {
    @Test func groupsTheSystemLeftoversInTheirOwnSectionAtTheEnd() {
        let info = AppBundleInfo(url: URL(filePath: "/Applications/Foo.app"), bundleID: "com.foo", name: "Foo")
        let cache = Leftover(item: CleanableItem(url: URL(filePath: "/home/Library/Caches/com.foo"), size: 1), kind: .caches)
        let daemon = Leftover(item: CleanableItem(url: URL(filePath: "/Library/LaunchDaemons/com.foo.plist"), size: 2), kind: .launchDaemons, needsAdministrator: true)
        let support = Leftover(item: CleanableItem(url: URL(filePath: "/Library/Application Support/Foo"), size: 3), kind: .applicationSupport, needsAdministrator: true)
        let app = InstalledApp(info: info, bundle: CleanableItem(url: info.url, size: 1), leftovers: [daemon, cache, support])

        let sections = AppItemSection.sections(of: app)

        #expect(sections.map(\.category) == [.application, .leftover(.caches), .systemLeftovers])
        #expect(sections.last?.items == [support.item, daemon.item])
        #expect(sections.last?.category.isProtectedByMacOS == false)
    }
}
