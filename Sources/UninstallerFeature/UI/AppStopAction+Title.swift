import SwiftUI

extension AppStopAction {
    /// The title of its button, the same in the details of the app and in its context menu.
    var title: Text {
        switch (force, uninstalls) {
        case (false, false):
            Text("Stop", bundle: .module, comment: "Button that stops a running app and the processes it runs in the background.")
        case (false, true):
            Text(
                "Stop and Uninstall",
                bundle: .module,
                comment: "Button that stops a running app and the processes it runs in the background, then asks to confirm uninstalling it."
            )
        case (true, false):
            Text(
                "Force Stop",
                bundle: .module,
                comment: "Button that ends an app and its background processes at once, losing what they haven’t saved. It’s offered when they didn’t stop when asked."
            )
        case (true, true):
            Text(
                "Force Stop and Uninstall",
                bundle: .module,
                comment: "Button that ends an app and its background processes at once, losing what they haven’t saved, then asks to confirm uninstalling it. It’s offered when they didn’t stop when asked."
            )
        }
    }
}
