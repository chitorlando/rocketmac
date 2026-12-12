import Foundation

/// Moves items only an administrator can change to the user's Trash, behind one password prompt.
public protocol PrivilegedTrashMoving: Sendable {
    /// Moves `items` to the Trash after running `preparations`, whose outcomes don't matter.
    func moveToTrash(_ items: [CleanableItem], after preparations: [[ShellCommand]]) async -> CleanupReport
}
