import RocketMacCore
import RocketMacUI
import SwiftUI

/// One file of the focused app, flagged when another copy of the app shares it, when macOS
/// protects it, or when it only possibly belongs to the app. Protected items stay selectable:
/// Full Disk Access lets RocketMac move them.
struct AppItemRow: View {
    let item: CleanableItem
    /// macOS protects the item, as it does apps' containers.
    var isProtected = false
    /// It only looks like the app's, so selecting the app leaves it out.
    var isPossibleMatch = false
    @ObservedObject var viewModel: UninstallerViewModel
    let theme: FeatureTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            CleanableItemRow(
                item: item,
                isSelected: viewModel.isSelected(item),
                isToggleEnabled: viewModel.canSelect(item),
                tint: theme.primary
            ) { viewModel.toggle(item) }

            if viewModel.isShared(item) || isProtected || isPossibleMatch {
                HStack(spacing: 6) {
                    if viewModel.isShared(item) {
                        SharedLeftoverBadge()
                    }
                    if isPossibleMatch {
                        PossibleMatchBadge()
                    }
                    if isProtected {
                        ProtectedLeftoverBadge()
                    }
                }
                .padding(.leading, 40)
            }
        }
    }
}
