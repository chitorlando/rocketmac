import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

struct LibrarySnapshotTests {
    @Test func listsTheChildrenOfExistingLocations() {
        let caches = LeftoverLocation(url: URL(filePath: "/home/Library/Caches"), kind: .caches, rules: [.bundleID])
        let missing = LeftoverLocation(url: URL(filePath: "/home/Library/Missing"), kind: .logs, rules: [.bundleID])
        let child = caches.url.appending(path: "com.foo.app")

        let snapshot = LibrarySnapshot(
            locations: [caches, missing],
            reader: FakeDirectoryReader(tree: [caches.url: [child]])
        )

        #expect(snapshot.candidates == [LeftoverCandidate(url: child, location: caches)])
    }

    @Test func readsTheJobsOfLaunchdPropertyListsOnly() {
        let daemons = LeftoverLocation(url: URL(filePath: "/Library/LaunchDaemons"), kind: .launchDaemons, rules: [.launchJob], scope: .system)
        let preferences = LeftoverLocation(url: URL(filePath: "/Library/Preferences"), kind: .preferences, rules: [.bundleID], scope: .system)
        let daemon = daemons.url.appending(path: "com.foo.updater.plist")
        let preference = preferences.url.appending(path: "com.foo.plist")
        let job = LaunchJobDefinition(label: "com.foo.updater", programPath: nil, runsAtLoad: true, keepsAlive: false, isDisabled: false)

        let snapshot = LibrarySnapshot(
            locations: [daemons, preferences],
            reader: FakeDirectoryReader(tree: [daemons.url: [daemon], preferences.url: [preference]]),
            launchJobs: FakeLaunchJobReader(jobs: [daemon: job, preference: job])
        )

        #expect(snapshot.candidates == [
            LeftoverCandidate(url: daemon, location: daemons, launchJob: job),
            LeftoverCandidate(url: preference, location: preferences)
        ])
    }
}
