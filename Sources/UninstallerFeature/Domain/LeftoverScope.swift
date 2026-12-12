/// Whose Library a leftover location belongs to, which decides who can remove its items.
public enum LeftoverScope: Hashable, Sendable {
    /// The user's own Library. The user can move its items to the Trash.
    case user
    /// A folder shared by every user, such as `/Library`. Moving its items needs an administrator.
    case system
}
