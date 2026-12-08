import RocketMacUI
import SwiftUI

/// Row of the Settings window that turns on or off the check for new versions Sparkle makes
/// about once a day (see `AppUpdater.automaticallyChecksForUpdates`).
struct AutomaticUpdateChecksToggle: View {
    @ObservedObject var updater: AppUpdater

    var body: some View {
        Toggle(isOn: isOn) {
            SettingLabel(
                title: Text(
                    "Check for updates automatically",
                    bundle: .module,
                    comment: "Setting of the app: whether it looks for a new version of RocketMac by itself."
                ),
                note: Text(
                    "About once a day, while RocketMac is open and connected to the internet.",
                    bundle: .module,
                    comment: "Note under the setting that looks for new versions of RocketMac by itself."
                )
            )
        }
    }

    private var isOn: Binding<Bool> {
        Binding {
            updater.automaticallyChecksForUpdates
        } set: { newValue in
            updater.setAutomaticallyChecksForUpdates(newValue)
        }
    }
}
