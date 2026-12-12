/// Removes an app from the permissions it was given in Privacy & Security.
public protocol PrivacyPermissionResetting: Sendable {
    /// Must run while the app is still in place: macOS only finds an app's permissions by its
    /// bundle ID while it knows where the app is.
    ///
    /// - Returns: Whether every permission of the app and its helpers was reset.
    func resetPermissions(of app: AppBundleInfo) async -> Bool
}
