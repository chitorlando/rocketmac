import Foundation

/// Why a whole administrator batch could not run.
public enum PrivilegedCommandError: LocalizedError, Equatable, Sendable {
    /// The user dismissed the administrator password prompt.
    case authorizationCancelled
    /// The batch ran but its results could not be read.
    case unreadableResult

    /// A technical detail only: features say what happened in their own words.
    public var errorDescription: String? {
        switch self {
        case .authorizationCancelled: "The administrator password prompt was dismissed."
        case .unreadableResult: "The results of the administrator commands couldn’t be read."
        }
    }
}
