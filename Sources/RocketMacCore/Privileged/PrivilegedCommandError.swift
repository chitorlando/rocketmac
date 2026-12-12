/// Why a whole administrator batch could not run.
public enum PrivilegedCommandError: Error, Equatable, Sendable {
    /// The user dismissed the administrator password prompt.
    case authorizationCancelled
    /// The batch ran but its results could not be read.
    case unreadableResult
}
