import Foundation
import RocketMacCore

/// The command that unloads the job a launchd property list declares, so it stops running
/// before the property list goes: `launchctl bootout system/<label>` for a daemon and
/// `launchctl bootout gui/<uid>/<label>` for an agent of the user's session.
enum LaunchJobBootout {
    static let launchctl = "/bin/launchctl"

    /// `nil` when the leftover declares no job.
    static func command(for leftover: Leftover, userID: UInt32) -> ShellCommand? {
        guard leftover.kind.isLaunchJob, let label = leftover.launchJobLabel else { return nil }
        let domain = leftover.kind == .launchDaemons ? "system" : "gui/\(userID)"
        return ShellCommand(launchctl, "bootout", "\(domain)/\(label)")
    }
}
