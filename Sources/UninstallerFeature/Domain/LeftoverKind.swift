/// What a leftover file is used for, so it can be grouped in the interface.
public enum LeftoverKind: String, CaseIterable, Hashable, Sendable {
    case applicationSupport
    case caches
    case preferences
    case containers
    case groupContainers
    case savedState
    case logs
    case webData
    case launchAgents
    case scripts
    /// Background programs launchd starts for the whole system, in `/Library/LaunchDaemons`.
    case launchDaemons
    /// Helpers that run as root, in `/Library/PrivilegedHelperTools`.
    case privilegedHelpers
    /// What the macOS installer recorded about a package it installed, in `/private/var/db/receipts`.
    case receipts
}

public extension LeftoverKind {
    /// Whether its items are launchd property lists, whose job may need unloading before removal.
    var isLaunchJob: Bool {
        self == .launchAgents || self == .launchDaemons
    }
}
