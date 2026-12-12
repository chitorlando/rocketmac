import Foundation

/// Finds the user's Trash folder on the volume that holds an item.
public protocol TrashFolderLocating: Sendable {
    /// `nil` when the volume has no Trash RocketMac can use.
    func trashFolder(forItemAt url: URL) -> URL?
}

/// `TrashFolderLocating` that asks the system for the Trash of the item's volume.
///
/// Moving an item to the Trash of another volume would copy it, which takes long for large
/// folders, so each item goes to the Trash of its own volume: `~/.Trash` when it shares the
/// home folder's volume, and `.Trashes/<uid>` on the root of any other, such as
/// `/System/Volumes/Data/.Trashes/501` when the home folder is on a second disk.
public struct VolumeTrashFolderLocator: TrashFolderLocating {
    /// Where the startup disk's files live: `/` itself is the read-only system volume.
    static let startupDataVolume = URL(filePath: "/System/Volumes/Data")

    private let owner: FileOwner

    public init(owner: FileOwner = .currentUser) {
        self.owner = owner
    }

    public func trashFolder(forItemAt url: URL) -> URL? {
        if let trash = try? FileManager.default.url(
            for: .trashDirectory,
            in: .userDomainMask,
            appropriateFor: url,
            create: false
        ) {
            return trash
        }
        guard let volume = try? url.resourceValues(forKeys: [.volumeURLKey]).volume else { return nil }
        let root = volume.path == "/" ? Self.startupDataVolume : volume
        return root.appending(path: ".Trashes/\(owner.userID)")
    }
}
