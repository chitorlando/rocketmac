import Darwin
import Foundation
import RocketMacCore
import Testing

@MainActor
struct UserRunningProcessesTests {
    /// A process with no ID the system ever gives, so it never runs.
    private let ended = RunningProcess(pid: Int32.max, executableURL: URL(filePath: "/bin/sleep"))

    /// Starts a process of the current user that waits for a minute unless it's stopped.
    private func startSleeper() throws -> Process {
        let sleeper = Process()
        sleeper.executableURL = URL(filePath: "/bin/sleep")
        sleeper.arguments = ["60"]
        try sleeper.run()
        return sleeper
    }

    @Test func reportsStandardizedExecutablesAndLeavesRocketMacOut() {
        let processes = UserRunningProcesses().runningProcesses()

        #expect(!processes.isEmpty)
        #expect(processes.allSatisfy { $0.executableURL == $0.executableURL.standardizedFileURL })
        #expect(!processes.contains { $0.pid == getpid() })
    }

    @Test func stoppingNothingSucceedsImmediately() async {
        #expect(await UserRunningProcesses(timeout: .zero).stop([], force: false))
    }

    @Test func stoppingAProcessThatAlreadyEndedSucceedsImmediately() async {
        #expect(await UserRunningProcesses(timeout: .zero).stop([ended], force: true))
    }

    @Test(arguments: [false, true])
    func stopsAProcessOfTheUser(force: Bool) async throws {
        let sleeper = try startSleeper()
        defer { if sleeper.isRunning { sleeper.terminate() } }
        let provider = UserRunningProcesses()
        let pid = sleeper.processIdentifier
        let process = try #require(provider.runningProcesses().first { $0.pid == pid })

        #expect(process.name == "sleep")
        #expect(await provider.stop([process], force: force))
        #expect(!provider.runningProcesses().contains { $0 == process })
    }
}
