/// How sure RocketMac is that a leftover belongs to the app, which decides whether selecting
/// the app selects it too.
public enum LeftoverConfidence: Hashable, Sendable {
    /// Its name or contents point to the app without doubt, so it is selected with the app.
    case clear
    /// It only looks like the app's, such as what is found inside a vendor's folder of the
    /// user's Library, or in a folder of a vendor recognized only by the developer name its
    /// copyright gives. It is listed but only selected by hand.
    case possible
}
