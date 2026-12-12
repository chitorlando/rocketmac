import RocketMacUI
import SwiftUI

/// The choice to remove the focused app from Privacy & Security when it is uninstalled. It is
/// on by default and can only change while the app itself is selected.
struct PrivacyResetSectionView: View {
    let app: InstalledApp
    @ObservedObject var viewModel: UninstallerViewModel
    let theme: FeatureTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Privacy & Security", bundle: .module, comment: "Group with the option to remove the app from the permissions of Privacy & Security.")
                .font(.headline)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                TriStateCheckbox(
                    state: viewModel.resetsPrivacy(of: app) ? .checked : .unchecked,
                    tint: theme.primary,
                    label: title
                ) { viewModel.togglePrivacyReset(of: app) }
                    .disabled(!viewModel.canChangePrivacyReset(of: app))

                VStack(alignment: .leading, spacing: 1) {
                    title
                    explanation
                        .font(.caption)
                        .foregroundStyle(.supportingText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.leading, 4)
        }
    }

    private var title: Text {
        Text(
            "Remove from Privacy & Security permissions",
            bundle: .module,
            comment: "Option that resets the permissions the user gave the app being uninstalled, such as Accessibility."
        )
    }

    private var explanation: Text {
        if viewModel.canChangePrivacyReset(of: app) {
            Text(
                "Resets the permissions you gave this app and its helpers, such as Accessibility or Input Monitoring, before it goes to the Trash.",
                bundle: .module,
                comment: "Explains the option that removes the app being uninstalled from Privacy & Security."
            )
        } else {
            Text(
                "Select the app itself to remove it from Privacy & Security too.",
                bundle: .module,
                comment: "Explains why the option that removes the app from Privacy & Security is off: the app itself isn't selected."
            )
        }
    }
}
