import Foundation
import RocketMacUI
import SwiftUI

/// Row of the Settings window with the version of the app and when RocketMac last looked for
/// a new one, and a button that looks for one at once, as Check for Updates… does.
struct UpdateCheckRow: View {
    @ObservedObject var updater: AppUpdater

    var body: some View {
        LabeledContent {
            Button(action: updater.checkForUpdates) {
                Text("Check Now", bundle: .module, comment: "Button of the Settings window that looks for a new version of RocketMac at once.")
            }
            .disabled(!updater.canCheckForUpdates)
        } label: {
            SettingLabel(title: versionTitle, note: lastCheckNote)
        }
    }

    /// The name of the app with its version, such as “RocketMac 1.1.1”.
    private var versionTitle: Text {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return Text(verbatim: ["RocketMac", version].compactMap { $0 }.joined(separator: " "))
    }

    private var lastCheckNote: Text {
        guard let date = updater.lastUpdateCheckDate else {
            return Text(
                "RocketMac hasn’t looked for updates yet.",
                bundle: .module,
                comment: "Note under the version of the app in the Settings window, before RocketMac has ever looked for a new version."
            )
        }
        return Text(
            "Last checked \(date.formatted(date: .abbreviated, time: .shortened)).",
            bundle: .module,
            comment: "Note under the version of the app in the Settings window. The argument is the date and time RocketMac last looked for a new version."
        )
    }
}
