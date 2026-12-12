import Foundation

/// Moves items only an administrator can change, such as those in `/Library`, to the user's
/// Trash on their own volume, behind a single password prompt for the whole batch.
///
/// Every item is moved, never deleted, and then handed to the user, so it can be put back or
/// emptied from Finder like anything else in the Trash. Jobs that must run first, such as
/// unloading a launchd job, go in the same batch, so the password is asked for once.
public struct PrivilegedTrashMover: PrivilegedTrashMoving {
    private let runner: any PrivilegedCommandRunning
    private let trashFolders: any TrashFolderLocating
    private let reader: any DirectoryReading
    private let owner: FileOwner

    public init(
        runner: any PrivilegedCommandRunning = PrivilegedCommandRunner(),
        trashFolders: any TrashFolderLocating = VolumeTrashFolderLocator(),
        reader: any DirectoryReading = LocalDirectoryReader(),
        owner: FileOwner = .currentUser
    ) {
        self.runner = runner
        self.trashFolders = trashFolders
        self.reader = reader
        self.owner = owner
    }

    /// Moves `items` to the Trash after running `preparations`, whose outcomes don't matter:
    /// an item is moved even when the job that prepares it fails.
    ///
    /// If the user dismisses the password prompt, every item fails as
    /// `CleanupFailureKind.authorizationCancelled` and stays where it was.
    @concurrent
    public func moveToTrash(_ items: [CleanableItem], after preparations: [[ShellCommand]] = []) async -> CleanupReport {
        var report = CleanupReport()
        let plan = plan(for: items.uniquedByID())
        for item in plan.unplaced {
            report.recordFailure(item, error: PrivilegedTrashError.noTrashFolder)
        }
        guard !plan.moves.isEmpty, !Task.isCancelled else { return report }

        let jobs = preparations + plan.folderJobs + plan.moves.map(moveJob) + [handOverJob(plan.moves)]
        let firstMove = preparations.count + plan.folderJobs.count
        do {
            let outcomes = try await runner.run(jobs)
            for (index, move) in plan.moves.enumerated() {
                let outcome = outcomes.indices.contains(firstMove + index) ? outcomes[firstMove + index] : nil
                record(outcome, of: move.item, in: &report)
            }
        } catch {
            plan.moves.forEach { report.recordFailure($0.item, error: error) }
        }
        return report
    }

    private struct Move {
        let item: CleanableItem
        let destination: URL
    }

    private struct Plan {
        var moves: [Move] = []
        var folderJobs: [[ShellCommand]] = []
        var unplaced: [CleanableItem] = []
    }

    private func plan(for items: [CleanableItem]) -> Plan {
        var plan = Plan()
        var namer = TrashDestinationNamer(reader: reader)
        var folders: [URL] = []
        for item in items {
            guard let folder = trashFolders.trashFolder(forItemAt: item.url) else {
                plan.unplaced.append(item)
                continue
            }
            if !folders.contains(folder) {
                folders.append(folder)
            }
            plan.moves.append(Move(item: item, destination: namer.destination(for: item.url, in: folder)))
        }
        plan.folderJobs = folders.map(folderJob)
        return plan
    }

    /// Makes sure the Trash folder exists and only the user can open it, as macOS keeps it.
    private func folderJob(_ folder: URL) -> [ShellCommand] {
        [
            ShellCommand("/bin/mkdir", "-p", folder.path),
            ShellCommand("/usr/sbin/chown", owner.chownArgument, folder.path),
            ShellCommand("/bin/chmod", "700", folder.path)
        ]
    }

    private func moveJob(_ move: Move) -> [ShellCommand] {
        [ShellCommand("/bin/mv", move.item.url.path, move.destination.path)]
    }

    /// Hands what was moved to the user, so Finder can empty it. Symbolic links are changed
    /// themselves, never followed.
    private func handOverJob(_ moves: [Move]) -> [ShellCommand] {
        [ShellCommand("/usr/sbin/chown", ["-R", "-P", owner.chownArgument] + moves.map(\.destination.path))]
    }

    private func record(_ outcome: PrivilegedJobOutcome?, of item: CleanableItem, in report: inout CleanupReport) {
        switch outcome {
        case .succeeded:
            report.recordSuccess(item)
        case .cancelled:
            report.recordFailure(item, error: PrivilegedCommandError.authorizationCancelled)
        case .failed(let message):
            report.recordFailure(item, error: PrivilegedTrashError.moveFailed(message: message))
        case nil:
            report.recordFailure(item, error: PrivilegedCommandError.unreadableResult)
        }
    }
}

/// Why `PrivilegedTrashMover` couldn't move an item. Shown only as a technical detail.
public enum PrivilegedTrashError: LocalizedError, Equatable, Sendable {
    /// The item's volume has no Trash RocketMac can use.
    case noTrashFolder
    /// Moving it failed; the message is what `mv` reported.
    case moveFailed(message: String)

    public var errorDescription: String? {
        switch self {
        case .noTrashFolder: "The volume of this item has no Trash."
        case .moveFailed(let message): message
        }
    }
}
