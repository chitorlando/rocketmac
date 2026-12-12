import Darwin

/// The user and group a file belongs to, such as those items moved to the Trash as root are
/// handed to, so Finder can empty them without asking for a password.
public struct FileOwner: Hashable, Sendable {
    public let userID: UInt32
    public let groupID: UInt32

    public init(userID: UInt32, groupID: UInt32) {
        self.userID = userID
        self.groupID = groupID
    }

    /// The user running RocketMac and their primary group.
    public static var currentUser: FileOwner {
        FileOwner(userID: getuid(), groupID: getgid())
    }

    /// The owner as `chown` takes it, such as "501:20".
    var chownArgument: String { "\(userID):\(groupID)" }
}
