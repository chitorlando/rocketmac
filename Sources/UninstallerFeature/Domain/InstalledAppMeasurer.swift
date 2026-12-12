import Foundation
import RocketMacCore

/// Measures an app bundle and its leftovers on disk.
struct InstalledAppMeasurer: Sendable {
    let sizer: any SizeCalculating

    func measure(_ info: AppBundleInfo, leftovers candidates: [LeftoverCandidate]) -> InstalledApp {
        let leftovers = candidates
            .map { candidate in
                Leftover(
                    item: item(at: candidate.url),
                    kind: candidate.location.kind,
                    needsAdministrator: candidate.location.needsAdministrator,
                    launchJobLabel: candidate.launchJob?.label,
                    confidence: candidate.confidence
                )
            }
            .sorted { $0.item.size > $1.item.size }
        return InstalledApp(info: info, bundle: item(at: info.url), leftovers: leftovers)
    }

    private func item(at url: URL) -> CleanableItem {
        CleanableItem(url: url, size: sizer.size(of: url))
    }
}
