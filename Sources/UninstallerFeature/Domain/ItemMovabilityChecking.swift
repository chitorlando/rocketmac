import Darwin
import Foundation

/// Tells whether the user can move an item without the administrator password.
public protocol ItemMovabilityChecking: Sendable {
    func userCanMove(_ url: URL) -> Bool
}

/// `ItemMovabilityChecking` that asks the file system, as moving the item would: the user must
/// be able to write to the folder that holds it and, for a folder such as an app bundle, to the
/// folder itself. In a folder only its owners may rename items in (sticky), the user must own
/// the item or that folder.
public struct FileSystemMovabilityChecker: ItemMovabilityChecking {
    public init() {}

    public func userCanMove(_ url: URL) -> Bool {
        let parent = url.deletingLastPathComponent()
        var item = stat()
        var folder = stat()
        guard lstat(url.path, &item) == 0,
              stat(parent.path, &folder) == 0,
              access(parent.path, W_OK | X_OK) == 0
        else { return false }
        if item.st_mode & S_IFMT == S_IFDIR, access(url.path, W_OK) != 0 {
            return false
        }
        if folder.st_mode & S_ISVTX != 0, item.st_uid != getuid(), folder.st_uid != getuid() {
            return false
        }
        return true
    }
}
