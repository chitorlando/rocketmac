import AppKit
import Darwin

/// `RunningProcessesProviding` backed by the kernel's process table, limited to the current
/// user's processes, the only ones RocketMac may stop.
///
/// A process that is an app, such as a menu bar helper, is asked to quit as the Dock does, so
/// it can save first; any other process gets `SIGTERM`, the signal launchd sends to stop a job.
/// Forcing ends an app as Force Quit does, and any other process with `SIGKILL`.
///
/// A process counts as ended once its ID no longer runs the same executable, so an ID the
/// system has given to a new process meanwhile is never signaled.
@MainActor
public struct UserRunningProcesses: RunningProcessesProviding {
    private let timeout: Duration
    private let pollInterval: Duration

    public init(timeout: Duration = .seconds(10), pollInterval: Duration = .milliseconds(200)) {
        self.timeout = timeout
        self.pollInterval = pollInterval
    }

    public func runningProcesses() -> [RunningProcess] {
        let ownID = getpid()
        return Self.processIDs().compactMap { pid in
            guard pid != ownID, let url = Self.executableURL(of: pid) else { return nil }
            return RunningProcess(pid: pid, executableURL: url)
        }
    }

    public func stop(_ processes: [RunningProcess], force: Bool) async -> Bool {
        let running = processes.filter { Self.isRunning($0) }
        let apps = running.compactMap { Self.signal($0, force: force) }
        return await waitUntilEnded(running, apps: apps)
    }

    /// Waits for the processes to end and, for those that are apps, for the system to see them
    /// quit, so that the running apps it reports next leave them out.
    private func waitUntilEnded(_ processes: [RunningProcess], apps: [NSRunningApplication]) async -> Bool {
        let deadline = ContinuousClock.now + timeout
        while processes.contains(where: { Self.isRunning($0) }) || apps.contains(where: { !$0.isTerminated }) {
            guard ContinuousClock.now < deadline else { return false }
            do {
                try await Task.sleep(for: pollInterval)
            } catch {
                return false
            }
        }
        return true
    }

    /// Asks the process to end, or ends it with `force`.
    ///
    /// - Returns: The app the process is, if it is one.
    private static func signal(_ process: RunningProcess, force: Bool) -> NSRunningApplication? {
        let app = NSRunningApplication(processIdentifier: process.pid)
        let didAskTheApp = app.map { force ? $0.forceTerminate() : $0.terminate() } ?? false
        if !didAskTheApp, isRunning(process) {
            kill(process.pid, force ? SIGKILL : SIGTERM)
        }
        return app
    }

    /// Whether the process still runs, and its ID wasn't given to another process meanwhile.
    private static func isRunning(_ process: RunningProcess) -> Bool {
        executableURL(of: process.pid)?.standardizedFileURL == process.executableURL
    }

    private static func processIDs() -> [pid_t] {
        let uid = UInt32(getuid())
        let bytes = proc_listpids(UInt32(PROC_UID_ONLY), uid, nil, 0)
        guard bytes > 0 else { return [] }
        // Room for processes started between the two calls.
        var pids = [pid_t](repeating: 0, count: Int(bytes) / MemoryLayout<pid_t>.stride + 32)
        let filled = pids.withUnsafeMutableBytes { buffer in
            proc_listpids(UInt32(PROC_UID_ONLY), uid, buffer.baseAddress, Int32(buffer.count))
        }
        guard filled > 0 else { return [] }
        return pids.prefix(Int(filled) / MemoryLayout<pid_t>.stride).filter { $0 > 0 }
    }

    private static func executableURL(of pid: pid_t) -> URL? {
        var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN) * 4)
        guard proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 else { return nil }
        let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
        return URL(filePath: String(decoding: bytes, as: UTF8.self))
    }
}
