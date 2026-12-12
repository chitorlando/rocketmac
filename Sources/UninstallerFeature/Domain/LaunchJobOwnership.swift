import Foundation
import RocketMacCore

/// Tells whether a launchd job belongs to an app: its `Label` is named after the app's bundle
/// ID, or its program, or the script or app it plainly hands to a launcher, is inside the bundle.
enum LaunchJobOwnership {
    static func belongs(_ job: LaunchJobDefinition, to app: AppBundleInfo) -> Bool {
        job.label.isNamed(afterBundleID: app.bundleID) || runsFromInside(app, job)
    }

    private static func runsFromInside(_ app: AppBundleInfo, _ job: LaunchJobDefinition) -> Bool {
        let bundlePath = app.url.standardizedFileURL.path
        return job.requiredItems.contains { item in
            let path = item.standardizedFileURL.path
            return path == bundlePath || path.hasPrefix(bundlePath + "/")
        }
    }
}
