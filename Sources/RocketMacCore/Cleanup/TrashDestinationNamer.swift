import Foundation

/// Picks the name an item takes in a Trash folder: its own, or, when that is taken, the name
/// followed by a number before its extension, as Finder does, such as "com.example 2.plist".
struct TrashDestinationNamer {
    private let reader: any DirectoryReading
    private var taken: Set<String> = []

    init(reader: any DirectoryReading) {
        self.reader = reader
    }

    /// A destination in `folder` that neither exists nor was handed out before.
    mutating func destination(for item: URL, in folder: URL) -> URL {
        let name = item.lastPathComponent
        let ext = (name as NSString).pathExtension
        let base = ext.isEmpty ? name : (name as NSString).deletingPathExtension
        var candidate = folder.appending(path: name)
        var number = 2
        while taken.contains(candidate.path) || reader.itemExists(at: candidate) {
            let numbered = ext.isEmpty ? "\(base) \(number)" : "\(base) \(number).\(ext)"
            candidate = folder.appending(path: numbered)
            number += 1
        }
        taken.insert(candidate.path)
        return candidate
    }
}
