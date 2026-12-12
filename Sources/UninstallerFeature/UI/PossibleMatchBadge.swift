import RocketMacUI
import SwiftUI

/// Marks a leftover that only possibly belongs to the app, so it isn't selected with it.
struct PossibleMatchBadge: View {
    var body: some View {
        StatusBadge(
            Text("Possible match", bundle: .module, comment: "Badge on a file that only possibly belongs to the app."),
            color: .purple
        )
        .help(explanation)
        .accessibilityHint(explanation)
    }

    private var explanation: Text {
        Text(
            "This item is in a folder of the app’s developer but isn’t clearly the app’s, so it isn’t selected automatically. Select it only if you’re sure.",
            bundle: .module,
            comment: "Explains why a file that only possibly belongs to the app is not selected when the app is."
        )
    }
}
