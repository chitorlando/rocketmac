import RocketMacCore
import SwiftUI

/// Button that opens Privacy & Security in System Settings, where the user removes an app from
/// the permissions it was given.
public struct PrivacySettingsButton: View {
    @Environment(\.permissionSettings) private var permissionSettings

    public init() {}

    public var body: some View {
        Button {
            permissionSettings.open(.privacy)
        } label: {
            Text("Open Privacy & Security Settings", bundle: .module, comment: "Button that opens the Privacy & Security pane of System Settings.")
        }
        .buttonStyle(.borderless)
    }
}
