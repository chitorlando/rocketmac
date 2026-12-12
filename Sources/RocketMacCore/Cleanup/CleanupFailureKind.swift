/// Why an item couldn't be moved to the Trash, in terms the user can act on.
public enum CleanupFailureKind: Hashable, Sendable {
    /// macOS doesn't let RocketMac touch it, such as another app's sandbox container.
    /// Full Disk Access, or moving it by hand in Finder, gets around it.
    case protectedByMacOS
    /// RocketMac isn't allowed to control Finder, which it asks to move protected apps to the
    /// Trash and to empty the Trash. Allowing it in the Automation settings gets around it.
    case finderAutomationDenied
    /// Another app has it open.
    case inUse
    /// It was gone before RocketMac got to it.
    case missing
    /// Moving it needed the administrator password, and the user dismissed the prompt.
    case authorizationCancelled
    case unknown
}
