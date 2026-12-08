import Foundation

/// Knows the current user's processes and can stop them, such as the helpers and agents an
/// app keeps running in the background, before removing its files.
@MainActor
public protocol RunningProcessesProviding {
    /// Every process of the current user whose executable it can tell, except RocketMac.
    func runningProcesses() -> [RunningProcess]

    /// Asks the processes to end and waits for them. With `force`, it ends them at once
    /// instead, so they can't save anything or ask the user first.
    /// Returns `true` when none of them is left running, including when none was.
    func stop(_ processes: [RunningProcess], force: Bool) async -> Bool
}
