import Foundation
import RocketMacCore
import UninstallerFeature

/// In-memory file tree: each folder maps to its children.
struct FakeDirectoryReader: DirectoryReading {
    let tree: [URL: [URL]]

    func itemExists(at url: URL) -> Bool { tree[url] != nil }

    func childItems(of directory: URL) throws -> [URL] { tree[directory] ?? [] }
}

/// Returns predefined launchd jobs keyed by property list URL.
struct FakeLaunchJobReader: LaunchJobReading {
    var jobs: [URL: LaunchJobDefinition] = [:]

    func job(at url: URL) -> LaunchJobDefinition? { jobs[url] }
}

/// Returns predefined sizes.
struct FakeSizeCalculator: SizeCalculating {
    let sizes: [URL: Int64]

    func size(of url: URL) -> Int64 { sizes[url] ?? 0 }
}

/// Returns a fixed list of apps regardless of the folders, and knows of others elsewhere.
struct FakeAppLocator: AppBundleLocating {
    let apps: [URL]
    var appsElsewhere: [URL] = []

    func applications(in folders: [URL]) -> [URL] { apps }

    func application(at url: URL) -> URL? {
        (apps + appsElsewhere).contains(url) ? url : nil
    }
}

/// Returns predefined identities keyed by app URL.
struct FakeAppInfoReader: AppInfoReading {
    let infos: [URL: AppBundleInfo]

    func info(forAppAt url: URL) -> AppBundleInfo? { infos[url] }
}

/// Emits a fixed list of scan events, optionally leaving the stream open.
///
/// Apps of `appsElsewhere` are only analyzed when the scan is asked to include them.
/// It can analyze those and the ones of its events, and no other.
struct StubAppScanner: InstalledAppScanning {
    let events: [AppScanEvent]
    var finishes = true
    var appsElsewhere: [InstalledApp] = []

    func scan(including otherApps: [URL]) -> AsyncStream<AppScanEvent> {
        let requestedPaths = Set(otherApps.map(\.standardizedFileURL.path))
        let requestedApps = appsElsewhere.filter { requestedPaths.contains($0.id.standardizedFileURL.path) }
        return AsyncStream { continuation in
            events.forEach { continuation.yield($0) }
            requestedApps.forEach { continuation.yield(.analyzed($0)) }
            if finishes { continuation.finish() }
        }
    }

    func canAnalyze(appAt url: URL) -> Bool {
        let path = url.standardizedFileURL.path
        return (analyzedApps + appsElsewhere).contains { $0.id.standardizedFileURL.path == path }
    }

    private var analyzedApps: [InstalledApp] {
        events.compactMap { event in
            guard case .analyzed(let app) = event else { return nil }
            return app
        }
    }
}

/// Running apps and processes kept in memory; quitting and stopping succeed unless told otherwise.
///
/// The apps of `running` run from their own bundle. `runningElsewhere` has the ones that
/// don't, such as those the system runs from a random path. `processes` are the processes of
/// the user. As on a Mac, an app quits with its main process, the one in `Contents/MacOS`, and
/// that process ends when the app quits.
@MainActor
final class FakeRunningApps: RunningAppsProviding, RunningProcessesProviding {
    /// What a call to `stop(_:force:)` asked for.
    struct StopRequest: Equatable {
        let processes: [RunningProcess]
        let force: Bool
    }

    var running: Set<URL>
    var runningElsewhere: [RunningApp] = []
    var processes: [RunningProcess] = []
    var quitSucceeds = true
    var stopSucceeds = true
    private(set) var quitRequests: [URL] = []
    private(set) var stopRequests: [StopRequest] = []

    init(running: Set<URL> = []) {
        self.running = Set(running.map(\.standardizedFileURL))
    }

    func runningApps() -> [RunningApp] {
        running.map { RunningApp(url: $0, bundleID: nil) } + runningElsewhere
    }

    func quit(appAt url: URL) async -> Bool {
        quitRequests.append(url)
        guard quitSucceeds else { return false }
        running.remove(url.standardizedFileURL)
        runningElsewhere.removeAll { $0.url == url }
        processes.removeAll { Self.isMainProcess($0, of: url) }
        return true
    }

    func runningProcesses() -> [RunningProcess] {
        processes
    }

    func stop(_ stopped: [RunningProcess], force: Bool) async -> Bool {
        stopRequests.append(StopRequest(processes: stopped, force: force))
        guard stopSucceeds else { return false }
        processes.removeAll { stopped.contains($0) }
        running = running.filter { app in !stopped.contains { Self.isMainProcess($0, of: app) } }
        runningElsewhere.removeAll { app in stopped.contains { Self.isMainProcess($0, of: app.url) } }
        return true
    }

    private static func isMainProcess(_ process: RunningProcess, of app: URL) -> Bool {
        process.executableURL.deletingLastPathComponent().path
            == app.standardizedFileURL.appending(path: "Contents/MacOS").path
    }
}
