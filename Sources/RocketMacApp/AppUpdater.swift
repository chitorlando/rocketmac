import Combine
import Foundation
import Sparkle

/// Keeps Sparkle alive for the app's lifetime and mirrors what its menu command and the
/// Settings window show: whether a check can start, whether Sparkle checks by itself, and when
/// it last checked.
@MainActor
final class AppUpdater: ObservableObject {
    @Published private(set) var canCheckForUpdates = false
    /// Whether Sparkle looks for a new version about once a day while the app is open.
    @Published private(set) var automaticallyChecksForUpdates = false
    /// When Sparkle last looked for a new version, or `nil` if it never has.
    @Published private(set) var lastUpdateCheckDate: Date?

    private let controller: SPUStandardUpdaterController

    init() {
        controller = SPUStandardUpdaterController(
            startingUpdater: false,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        controller.updater.publisher(for: \.canCheckForUpdates)
            .receive(on: RunLoop.main)
            .assign(to: &$canCheckForUpdates)
        controller.updater.publisher(for: \.automaticallyChecksForUpdates)
            .receive(on: RunLoop.main)
            .assign(to: &$automaticallyChecksForUpdates)
        // Sparkle 2.10 announces each new date to observers, though its header doesn't say so.
        controller.updater.publisher(for: \.lastUpdateCheckDate)
            .receive(on: RunLoop.main)
            .assign(to: &$lastUpdateCheckDate)

        // A package executable launched by swift run (or a test host) cannot
        // replace itself as an installed app. Use make run to test updates.
        if Bundle.main.bundleURL.pathExtension == "app" {
            controller.startUpdater()
        }
    }

    func checkForUpdates() {
        controller.checkForUpdates(nil)
    }

    /// Turns the daily check on or off. Sparkle keeps the choice, which also answers the
    /// question it asks about it on the first launches.
    func setAutomaticallyChecksForUpdates(_ isOn: Bool) {
        controller.updater.automaticallyChecksForUpdates = isOn
    }
}
