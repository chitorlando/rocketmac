/// Carries out an uninstall: everything it removes goes to the Trash.
public protocol Uninstalling: Sendable {
    func uninstall(_ plan: UninstallPlan) async -> UninstallReport

    /// How many items of the plan need the administrator password, worked out before anything
    /// runs, so the user can be told the password will be asked for.
    func administratorItemCount(in plan: UninstallPlan) -> Int
}
