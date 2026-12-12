import RocketMacCore

/// Decides whether a Library file name belongs to an app, and how strongly.
public enum LeftoverMatcher {
    /// App names shorter than this are too generic to identify an app.
    static let minimumAppNameLength = 3

    /// The strongest rule that matches, or `nil` when the file does not belong to the app.
    /// Comparisons ignore case and a trailing ".plist", ".savedState", ".binarycookies" or ".bom".
    ///
    /// - Parameter launchJob: The job the file declares, for the `.launchJob` rule.
    public static func strength(
        of fileName: String,
        for app: AppBundleInfo,
        rules: [MatchRule],
        launchJob: LaunchJobDefinition? = nil
    ) -> MatchStrength? {
        let name = LeftoverName(fileName).value
        let bundleID = app.bundleID.lowercased()
        return rules
            .filter { matches(name, bundleID: bundleID, app: app, launchJob: launchJob, rule: $0) }
            .map { MatchStrength(rule: $0, specificity: bundleID.count) }
            .max()
    }

    /// The strongest rule of the candidate's location that matches.
    public static func strength(of candidate: LeftoverCandidate, for app: AppBundleInfo) -> MatchStrength? {
        strength(
            of: candidate.url.lastPathComponent,
            for: app,
            rules: candidate.location.rules,
            launchJob: candidate.launchJob
        )
    }

    private static func matches(
        _ name: String,
        bundleID: String,
        app: AppBundleInfo,
        launchJob: LaunchJobDefinition?,
        rule: MatchRule
    ) -> Bool {
        switch rule {
        case .bundleID:
            name == bundleID
        case .bundleIDPrefix:
            name.hasPrefix(bundleID + ".")
        case .groupContainer:
            name.hasSuffix("." + bundleID)
        case .appName:
            appNames(of: app).contains(name)
        case .executableName:
            app.executableName.map { $0.count >= minimumAppNameLength && $0.lowercased() == name } ?? false
        case .launchJob:
            launchJob.map { LaunchJobOwnership.belongs($0, to: app) } ?? false
        }
    }

    private static func appNames(of app: AppBundleInfo) -> Set<String> {
        Set(([app.name] + app.alternateNames)
            .filter { $0.count >= minimumAppNameLength }
            .map { $0.lowercased() })
    }
}
