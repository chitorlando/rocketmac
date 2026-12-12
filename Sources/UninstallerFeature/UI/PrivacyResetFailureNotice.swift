import RocketMacUI
import SwiftUI

/// Says which uninstalled apps are still listed in Privacy & Security, how to remove them by
/// hand, and opens it.
struct PrivacyResetFailureNotice: View {
    let appNames: [String]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text(
                        "\(appNames.formatted(.list(type: .and))) is still in Privacy & Security",
                        bundle: .module,
                        comment: "Title of the notice after uninstalling, when the permissions of some apps couldn't be reset. The argument lists their names, such as “Notes and Zoom”."
                    )
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                }
                .font(.headline)
                .foregroundStyle(.yellow)

                Text(
                    "macOS didn’t let RocketMac remove its permissions. In System Settings, open Privacy & Security, find it in each list, such as Accessibility, select it and click the minus button.",
                    bundle: .module,
                    comment: "Explains how to remove an uninstalled app from Privacy & Security by hand, after RocketMac couldn't reset its permissions."
                )
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

                PrivacySettingsButton()
                    .foregroundStyle(.tint)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
