import Foundation
import RocketMacCore

/// How a single maintenance task ended.
public enum MaintenanceOutcome: Equatable, Sendable {
    case succeeded
    case failed(MaintenanceError)

    /// The outcome of a task that ran in the administrator batch.
    init(_ outcome: PrivilegedJobOutcome) {
        switch outcome {
        case .succeeded: self = .succeeded
        case .cancelled: self = .failed(.authorizationCancelled)
        case .failed(let message): self = .failed(.failed(message: message))
        }
    }
}
