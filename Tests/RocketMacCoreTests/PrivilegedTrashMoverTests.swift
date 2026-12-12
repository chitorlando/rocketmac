import Foundation
import RocketMacCore
import Testing

struct PrivilegedTrashMoverTests {
    private let trash = URL(filePath: "/System/Volumes/Data/.Trashes/501")
    private let owner = FileOwner(userID: 501, groupID: 20)
    private let support = CleanableItem(url: URL(filePath: "/Library/Application Support/Logi"), size: 1_000)
    private let daemon = CleanableItem(url: URL(filePath: "/Library/LaunchDaemons/com.logi.ghub.updater.plist"), size: 4)
    private let unload = [ShellCommand("/bin/launchctl", "bootout", "system/com.logi.ghub.updater")]

    private func mover(_ runner: SpyPrivilegedCommandRunner, existing: Set<URL> = [], trashFolders: FakeTrashFolders = FakeTrashFolders()) -> PrivilegedTrashMover {
        PrivilegedTrashMover(runner: runner, trashFolders: trashFolders, reader: FakeExistingItems(existing: existing), owner: owner)
    }

    @Test func movesEveryItemToTheTrashOfItsVolumeInOneBatch() async throws {
        let runner = SpyPrivilegedCommandRunner()

        let report = await mover(runner).moveToTrash([support, daemon], after: [unload])

        let batches = await runner.batches
        #expect(batches.count == 1)
        let jobs = try #require(batches.first)
        #expect(jobs.map { $0.map(\.commandLine) } == [
            ["/bin/launchctl bootout system/com.logi.ghub.updater"],
            [
                "/bin/mkdir -p /System/Volumes/Data/.Trashes/501",
                "/usr/sbin/chown 501:20 /System/Volumes/Data/.Trashes/501",
                "/bin/chmod 700 /System/Volumes/Data/.Trashes/501"
            ],
            ["/bin/mv '/Library/Application Support/Logi' /System/Volumes/Data/.Trashes/501/Logi"],
            ["/bin/mv /Library/LaunchDaemons/com.logi.ghub.updater.plist /System/Volumes/Data/.Trashes/501/com.logi.ghub.updater.plist"],
            ["/usr/sbin/chown -R -P 501:20 /System/Volumes/Data/.Trashes/501/Logi /System/Volumes/Data/.Trashes/501/com.logi.ghub.updater.plist"]
        ])
        #expect(report.removedCount == 2)
        #expect(report.freedBytes == 1_004)
        #expect(report.failures.isEmpty)
    }

    @Test func neverDeletesAnything() async throws {
        let runner = SpyPrivilegedCommandRunner()

        _ = await mover(runner).moveToTrash([support, daemon])

        let executables = Set(try #require(await runner.batches.first).joined().map(\.executable.path))
        #expect(executables == ["/bin/mkdir", "/usr/sbin/chown", "/bin/chmod", "/bin/mv"])
    }

    @Test func numbersNamesTakenInTheTrash() async throws {
        let runner = SpyPrivilegedCommandRunner()
        let preference = CleanableItem(url: URL(filePath: "/Library/Preferences/com.logi.ghub.updater.plist"), size: 1)

        _ = await mover(runner, existing: [trash.appending(path: "Logi")]).moveToTrash([support, daemon, preference])

        let moves = try #require(await runner.batches.first).joined().filter { $0.executable.path == "/bin/mv" }
        #expect(moves.map { $0.arguments[1] } == [
            trash.appending(path: "Logi 2").path,
            trash.appending(path: "com.logi.ghub.updater.plist").path,
            trash.appending(path: "com.logi.ghub.updater 2.plist").path
        ])
    }

    @Test func ignoresHowThePreparationsEnd() async {
        let runner = SpyPrivilegedCommandRunner { jobs in
            [.failed(message: "Boot-out failed: 3: No such process")] + Array(repeating: .succeeded, count: jobs.count - 1)
        }

        let report = await mover(runner).moveToTrash([daemon], after: [unload])

        #expect(report.removedCount == 1)
        #expect(report.failures.isEmpty)
    }

    @Test func reportsEachItemThatCouldNotBeMoved() async {
        let runner = SpyPrivilegedCommandRunner { jobs in
            [.succeeded, .failed(message: "mv: Operation not permitted"), .succeeded, .succeeded].prefix(jobs.count).map { $0 }
        }

        let report = await mover(runner).moveToTrash([support, daemon])

        #expect(report.removedCount == 1)
        #expect(report.failures.map(\.item) == [support])
        #expect(report.failures.first?.reason == "mv: Operation not permitted")
    }

    @Test func keepsEverythingWhenThePasswordPromptIsDismissed() async {
        let runner = SpyPrivilegedCommandRunner(throwing: PrivilegedCommandError.authorizationCancelled)

        let report = await mover(runner).moveToTrash([support, daemon])

        #expect(report.removedCount == 0)
        #expect(report.failures.map(\.kind) == [.authorizationCancelled, .authorizationCancelled])
    }

    @Test func reportsJobsSkippedByADismissedPromptAsCancelled() async {
        let runner = SpyPrivilegedCommandRunner { jobs in Array(repeating: .cancelled, count: jobs.count) }

        let report = await mover(runner).moveToTrash([support])

        #expect(report.failures.map(\.kind) == [.authorizationCancelled])
    }

    @Test func failsItemsOnAVolumeWithoutATrash() async {
        let runner = SpyPrivilegedCommandRunner()

        let report = await mover(runner, trashFolders: FakeTrashFolders(volumesWithoutTrash: ["/Library/LaunchDaemons"])).moveToTrash([daemon])

        #expect(report.failures.map(\.item) == [daemon])
        #expect(await runner.batches.isEmpty)
    }

    @Test func asksForNothingWithoutItems() async {
        let runner = SpyPrivilegedCommandRunner()

        let report = await mover(runner).moveToTrash([], after: [unload])

        #expect(report == CleanupReport())
        #expect(await runner.batches.isEmpty)
    }
}
