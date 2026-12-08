import Foundation

/// A process of the current user, as the kernel reports it, such as a helper an app
/// leaves running in the background.
public struct RunningProcess: Hashable, Sendable {
    public let pid: Int32
    /// Standardized URL of the executable it runs.
    public let executableURL: URL

    public init(pid: Int32, executableURL: URL) {
        self.pid = pid
        self.executableURL = executableURL.standardizedFileURL
    }
}

public extension RunningProcess {
    /// The name of its executable, such as “Vivaldi Helper (Renderer)”.
    var name: String { executableURL.lastPathComponent }

    /// Whether its executable is inside the bundle or folder at `url`, at any depth.
    func runs(fromInside url: URL) -> Bool {
        let folder = url.standardizedFileURL.path
        return executableURL.path.hasPrefix(folder.hasSuffix("/") ? folder : folder + "/")
    }
}
