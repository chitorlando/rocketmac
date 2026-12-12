import Foundation
import RocketMacCore

/// Records every batch it is asked to run, so no test ever asks for a password. It answers
/// with the configured outcomes, success for every job by default, or fails the whole batch.
actor SpyPrivilegedCommandRunner: PrivilegedCommandRunning {
    private let outcomes: (([[ShellCommand]]) -> [PrivilegedJobOutcome])?
    private let error: (any Error)?
    private(set) var batches: [[[ShellCommand]]] = []

    init(outcomes: (([[ShellCommand]]) -> [PrivilegedJobOutcome])? = nil, throwing error: (any Error)? = nil) {
        self.outcomes = outcomes
        self.error = error
    }

    func run(_ jobs: [[ShellCommand]]) async throws -> [PrivilegedJobOutcome] {
        batches.append(jobs)
        if let error { throw error }
        return outcomes?(jobs) ?? Array(repeating: .succeeded, count: jobs.count)
    }
}

/// Puts every item in one Trash folder, unless it is on a volume without one.
struct FakeTrashFolders: TrashFolderLocating {
    var folder = URL(filePath: "/System/Volumes/Data/.Trashes/501")
    var volumesWithoutTrash: [String] = []

    func trashFolder(forItemAt url: URL) -> URL? {
        volumesWithoutTrash.contains { url.path.hasPrefix($0) } ? nil : folder
    }
}

/// Knows which items exist, and nothing else.
struct FakeExistingItems: DirectoryReading {
    var existing: Set<URL> = []

    func itemExists(at url: URL) -> Bool { existing.contains(url) }

    func childItems(of directory: URL) throws -> [URL] { [] }
}
