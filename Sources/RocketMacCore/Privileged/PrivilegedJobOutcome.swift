/// How a single job of an administrator batch ended.
public enum PrivilegedJobOutcome: Equatable, Sendable {
    case succeeded
    /// The user dismissed the administrator password prompt, so the job never ran.
    case cancelled
    /// A command of the job failed; the message is what the tool reported.
    case failed(message: String)
}
