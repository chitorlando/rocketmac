import Foundation

/// Finds the installed apps a review checks.
public protocol AppFinding: Sendable {
    /// Each app once, sorted by name.
    func apps() -> [URL]
}

/// Finds the apps at the top of the application folders and in their subfolders, one level
/// down, such as `/Applications/Utilities`. Apps inside other apps and hidden items are left out,
/// and so are the apps it's told to leave out, such as the one that runs the review.
public struct ApplicationFolderAppFinder: AppFinding {
    private static let appExtension = "app"

    private let folders: [URL]
    private let reader: any DirectoryReading
    private let excludedPaths: Set<String>

    /// - Parameter excludedApps: Apps left out wherever they are found. Only the copy at each
    ///   of these URLs is left out: another copy of the same app is still found.
    public init(
        folders: [URL],
        reader: any DirectoryReading = LocalDirectoryReader(),
        excluding excludedApps: [URL] = []
    ) {
        self.folders = folders
        self.reader = reader
        excludedPaths = Set(excludedApps.map(\.standardizedFileURL.path))
    }

    public func apps() -> [URL] {
        var seenPaths: Set<String> = []
        return folders
            .flatMap { folder in
                visibleItems(in: folder).flatMap { item in
                    isApp(item) ? [item] : visibleItems(in: item).filter(isApp)
                }
            }
            .filter { !excludedPaths.contains($0.standardizedFileURL.path) }
            .filter { seenPaths.insert($0.standardizedFileURL.path).inserted }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }

    /// The items of a folder, or none when it's a file or can't be read.
    private func visibleItems(in folder: URL) -> [URL] {
        ((try? reader.childItems(of: folder)) ?? []).filter { !$0.lastPathComponent.hasPrefix(".") }
    }

    private func isApp(_ url: URL) -> Bool {
        url.pathExtension.lowercased() == Self.appExtension
    }
}
