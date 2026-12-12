import Foundation

extension AppItemSection.Category {
    var title: String {
        switch self {
        case .application:
            String(localized: "Application", bundle: .module, comment: "Group that contains the app itself.")
        case .leftover(let kind):
            kind.title
        case .systemLeftovers:
            String(
                localized: "System Folders (Needs Your Password)",
                bundle: .module,
                comment: "Group of an app's files in folders shared by every user, such as /Library. Removing them asks for the administrator password."
            )
        }
    }
}
