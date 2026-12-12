import RocketMacUI
import SwiftUI

/// Everything that belongs to the focused app, grouped by kind.
struct AppDetailView: View {
    let app: InstalledApp
    @ObservedObject var viewModel: UninstallerViewModel
    let theme: FeatureTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            AppDetailHeader(app: app, theme: theme)

            if viewModel.isRunning(app) || !viewModel.backgroundProcesses(of: app).isEmpty {
                RunningAppNotice(app: app, viewModel: viewModel)
            }

            Divider()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    ForEach(AppItemSection.sections(of: app)) { section in
                        AppItemSectionView(section: section, viewModel: viewModel, theme: theme)
                    }
                    PrivacyResetSectionView(app: app, viewModel: viewModel, theme: theme)
                }
            }
            .scrollIndicators(.never)
        }
    }
}
