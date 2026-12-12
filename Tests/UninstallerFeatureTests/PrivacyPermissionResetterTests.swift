import Foundation
import os
import RocketMacCore
import Testing
import UninstallerFeature

struct PrivacyPermissionResetterTests {
    private let ghub = AppBundleInfo(url: URL(filePath: "/Applications/lghub.app"), bundleID: "com.logi.ghub", name: "lghub")

    private var bundle: URL { ghub.url }
    private var agent: URL { bundle.appending(path: "Contents/MacOS/lghub_agent.app") }
    private var loginItem: URL { bundle.appending(path: "Contents/Library/LoginItems/LGHUB Launcher.app") }
    private var sparkle: URL { bundle.appending(path: "Contents/Helpers/Autoupdate.app") }

    private var helpers: EmbeddedHelperFinder {
        EmbeddedHelperFinder(
            reader: FakeDirectoryReader(tree: [
                bundle.appending(path: "Contents/MacOS"): [bundle.appending(path: "Contents/MacOS/lghub"), agent],
                bundle.appending(path: "Contents/Helpers"): [sparkle],
                bundle.appending(path: "Contents/Library/LoginItems"): [loginItem],
                bundle.appending(path: "Contents/Library/LaunchServices"): [
                    bundle.appending(path: "Contents/Library/LaunchServices/com.logi.ghub.helper"),
                    bundle.appending(path: "Contents/Library/LaunchServices/helper")
                ]
            ]),
            infoReader: FakeAppInfoReader(infos: [
                agent: AppBundleInfo(url: agent, bundleID: "com.logi.ghub.agent", name: "lghub_agent"),
                loginItem: AppBundleInfo(url: loginItem, bundleID: "com.logi.launcher", name: "LGHUB Launcher"),
                sparkle: AppBundleInfo(url: sparkle, bundleID: "org.sparkle-project.Sparkle.Autoupdate", name: "Autoupdate")
            ])
        )
    }

    @Test func findsTheHelpersOfTheAppsOwnVendor() {
        #expect(helpers.helperBundleIDs(of: ghub) == ["com.logi.ghub.agent", "com.logi.launcher", "com.logi.ghub.helper"])
    }

    @Test func resetsTheAppAndEachHelper() async {
        let runner = SpyCommandRunner()

        let didReset = await PrivacyPermissionResetter(runner: runner, helpers: helpers).resetPermissions(of: ghub)

        #expect(didReset)
        #expect(await runner.commandLines == [
            "/usr/bin/tccutil reset All com.logi.ghub",
            "/usr/bin/tccutil reset All com.logi.ghub.agent",
            "/usr/bin/tccutil reset All com.logi.launcher",
            "/usr/bin/tccutil reset All com.logi.ghub.helper"
        ])
    }

    @Test func reportsAFailedReset() async {
        let runner = SpyCommandRunner(failing: ["/usr/bin/tccutil"])

        let didReset = await PrivacyPermissionResetter(runner: runner, helpers: helpers).resetPermissions(of: ghub)

        #expect(!didReset)
        #expect(await runner.commandLines.count == 4)
    }

    @Test func onlyCountsHelpersNamedAfterTheAppWhenItsBundleIDNamesNoVendor() {
        let app = AppBundleInfo(url: URL(filePath: "/Applications/Tool.app"), bundleID: "io.github.tool", name: "Tool")
        let own = app.url.appending(path: "Contents/MacOS/Agent.app")
        let other = app.url.appending(path: "Contents/MacOS/Other.app")
        let finder = EmbeddedHelperFinder(
            reader: FakeDirectoryReader(tree: [app.url.appending(path: "Contents/MacOS"): [own, other]]),
            infoReader: FakeAppInfoReader(infos: [
                own: AppBundleInfo(url: own, bundleID: "io.github.tool.agent", name: "Agent"),
                other: AppBundleInfo(url: other, bundleID: "io.github.other", name: "Other")
            ])
        )

        #expect(finder.helperBundleIDs(of: app) == ["io.github.tool.agent"])
    }
}

/// Remembers which commands had run when each item was removed.
final class CommandOrderRemover: ItemRemoving {
    private let commands: SpyCommandRunner
    private let log = OSAllocatedUnfairLock<[URL: [String]]>(initialState: [:])

    init(commands: SpyCommandRunner) {
        self.commands = commands
    }

    func remove(_ url: URL) async throws {
        let ran = await commands.commandLines
        log.withLock { $0[url] = ran }
    }

    func commandsRun(before url: URL) -> [String]? {
        log.withLock { $0[url] }
    }
}
