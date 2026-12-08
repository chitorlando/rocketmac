/// A way to stop an app from the uninstaller: alone or before uninstalling it, asking it to
/// quit or forcing it to.
struct AppStopAction: Hashable, Sendable {
    /// Whether it asks to confirm uninstalling the app once it stopped.
    let uninstalls: Bool
    /// Whether it ends the app and its processes at once, losing what they haven't saved.
    let force: Bool

    static let stop = AppStopAction(uninstalls: false, force: false)
    static let stopAndUninstall = AppStopAction(uninstalls: true, force: false)

    /// The same action, forcing the app to stop.
    var forced: AppStopAction {
        AppStopAction(uninstalls: uninstalls, force: true)
    }
}

extension UninstallerViewModel {
    /// Stops the app as `action` says, and asks to confirm uninstalling it if it does.
    func perform(_ action: AppStopAction, on app: InstalledApp) async {
        if action.uninstalls {
            await stopAndUninstall(app, force: action.force)
        } else {
            await stop(app, force: action.force)
        }
    }
}
