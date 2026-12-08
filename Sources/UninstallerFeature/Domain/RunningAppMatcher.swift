import Foundation
import RocketMacCore

/// Tells which listed apps are open, from the running apps the system reports, and which
/// processes run from inside each one, from the processes of the current user.
///
/// An app is open when one runs from its bundle. It is also taken as open when a running app
/// that runs from no listed bundle has its bundle identifier: Gatekeeper runs a quarantined
/// app, such as one just downloaded, from a random read-only path (app translocation), so
/// its URL doesn't say where the app is. Every listed copy with that identifier counts then,
/// since nothing tells which one it is, and removing an open app's files could lose data.
///
/// The processes of an app are the ones whose executable is inside its bundle, such as its
/// helpers and the agents it leaves running in the background, and inside the places the
/// system runs it from instead.
struct RunningAppMatcher {
    private let runningURLs: Set<URL>
    /// URLs of the running apps that run from no listed bundle, by lowercased bundle identifier.
    private let instancesElsewhere: [String: [URL]]
    /// Processes inside a listed bundle, by the path of that bundle.
    private let processesByBundlePath: [String: [RunningProcess]]
    /// Processes inside a running app that runs from no listed bundle, by its lowercased
    /// bundle identifier.
    private let processesElsewhere: [String: [RunningProcess]]

    init(runningApps: [RunningApp], processes: [RunningProcess] = [], listedApps: [InstalledApp]) {
        let listedURLs = Set(listedApps.map(\.id.standardizedFileURL))
        var instancesElsewhere: [String: [URL]] = [:]
        for app in runningApps where !listedURLs.contains(app.url) {
            guard let bundleID = app.bundleID else { continue }
            instancesElsewhere[bundleID.lowercased(), default: []].append(app.url)
        }
        runningURLs = Set(runningApps.map(\.url))
        self.instancesElsewhere = instancesElsewhere

        let listedPaths = Set(listedURLs.map(\.path))
        var processesByBundlePath: [String: [RunningProcess]] = [:]
        var processesElsewhere: [String: [RunningProcess]] = [:]
        for process in processes {
            if let path = Self.listedBundlePath(holding: process, in: listedPaths) {
                processesByBundlePath[path, default: []].append(process)
            } else if let bundleID = instancesElsewhere.first(where: { _, urls in
                urls.contains { process.runs(fromInside: $0) }
            })?.key {
                processesElsewhere[bundleID, default: []].append(process)
            }
        }
        self.processesByBundlePath = processesByBundlePath
        self.processesElsewhere = processesElsewhere
    }

    func isRunning(_ app: InstalledApp) -> Bool {
        runningURLs.contains(app.id.standardizedFileURL) || !instancesElsewhere(of: app).isEmpty
    }

    /// URLs of the running apps taken as `app` though they run from another place.
    func instancesElsewhere(of app: InstalledApp) -> [URL] {
        instancesElsewhere[app.info.bundleID.lowercased()] ?? []
    }

    /// Processes that run from inside `app`, or from the places the system runs it from instead.
    /// While the app is open, its own process is among them.
    func processes(of app: InstalledApp) -> [RunningProcess] {
        let inside = processesByBundlePath[app.id.standardizedFileURL.path] ?? []
        return inside + (processesElsewhere[app.info.bundleID.lowercased()] ?? [])
    }

    /// Path of the outermost listed bundle that holds the executable of `process`, if any.
    private static func listedBundlePath(holding process: RunningProcess, in listedPaths: Set<String>) -> String? {
        var folder = ""
        for component in process.executableURL.deletingLastPathComponent().pathComponents.dropFirst() {
            folder += "/" + component
            if listedPaths.contains(folder) {
                return folder
            }
        }
        return nil
    }
}
