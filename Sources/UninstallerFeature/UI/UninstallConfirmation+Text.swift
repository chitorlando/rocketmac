import RocketMacUI
import SwiftUI

extension UninstallConfirmation {
    /// Most apps the title names. With more, it counts them instead.
    private static let maximumNamedApps = 3

    /// The question, such as “Uninstall Notes and Zoom?”.
    var title: Text {
        if appNames.isEmpty {
            return Text(
                "Move \(leftoverCount) leftover items to the Trash?",
                bundle: .module,
                comment: "Title of the dialog that asks before uninstalling, when only leftover files of apps are selected. The argument is how many."
            )
        }
        if appNames.count > Self.maximumNamedApps {
            return Text(
                "Uninstall \(appNames.count) apps?",
                bundle: .module,
                comment: "Title of the dialog that asks before uninstalling more than three apps. The argument is how many."
            )
        }
        return Text(
            "Uninstall \(appNames.formatted(.list(type: .and)))?",
            bundle: .module,
            comment: "Title of the dialog that asks before uninstalling a few apps. The argument lists their names, such as “Notes and Zoom”."
        )
    }

    /// What goes to the Trash with the apps, the space it all takes up, that it can be put back
    /// and, when some of it needs the administrator password, that it will be asked for.
    var message: Text {
        guard administratorItemCount > 0 else { return contentsMessage }
        return Text(
            "\(contentsMessage) \(passwordMessage)",
            bundle: .module,
            comment: "Message of the dialog that asks before uninstalling, when some items need the administrator password. The first argument says what goes to the Trash, the second that the password will be asked for."
        )
    }

    private var passwordMessage: Text {
        Text(
            "You’ll be asked for your administrator password once to move \(administratorItemCount) items.",
            bundle: .module,
            comment: "Part of the message of the dialog that asks before uninstalling, when some items need the administrator password, such as files in folders shared by every user or an app owned by the system. The argument is how many."
        )
    }

    private var contentsMessage: Text {
        guard !appNames.isEmpty, leftoverCount > 0 else {
            return Text(
                "That’s \(size.formattedByteCount) in all. You can put everything back from the Trash.",
                bundle: .module,
                comment: "Message of the dialog that asks before uninstalling, when there are no leftovers besides the apps or only leftovers. The argument is a size, such as “1.2 GB”."
            )
        }
        return Text(
            "\(leftoverCount) leftover items will also be moved to the Trash, \(size.formattedByteCount) in all. You can put everything back from there.",
            bundle: .module,
            comment: "Message of the dialog that asks before uninstalling apps. The arguments are how many of their leftover files go to the Trash with them, and the size of everything, such as “1.2 GB”."
        )
    }
}
