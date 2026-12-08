import RocketMacUI
import SwiftUI

/// Marks an app that isn't open but has processes running in the background, such as an agent.
/// It can be uninstalled, and its details offer to stop those processes first.
struct BackgroundProcessesBadge: View {
    var body: some View {
        StatusBadge(Text(Image(systemName: "gearshape.2.fill")), color: .blue)
            .help(Text(
                "Some processes of this app are running in the background.",
                bundle: .module,
                comment: "Tooltip of the badge on an app that isn’t open but has processes running in the background."
            ))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(
                "Running in the background",
                bundle: .module,
                comment: "Accessibility label of the badge on an app that isn’t open but has processes running in the background."
            ))
    }
}
