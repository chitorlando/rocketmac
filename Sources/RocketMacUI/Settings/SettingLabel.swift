import SwiftUI

/// Name of a setting in the Settings window, with what the user has to know about it under it.
public struct SettingLabel: View {
    let title: Text
    let note: Text?

    /// - Parameters:
    ///   - title: Name of the setting.
    ///   - note: What the user has to know about the setting, shown under its name.
    public init(title: Text, note: Text? = nil) {
        self.title = title
        self.note = note
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            title
            if let note {
                note
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
