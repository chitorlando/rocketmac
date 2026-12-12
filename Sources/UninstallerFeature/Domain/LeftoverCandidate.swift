import Foundation
import RocketMacCore

/// An item of the Library that may belong to an app, together with the folder it was found in.
public struct LeftoverCandidate: Hashable, Sendable {
    public let url: URL
    public let location: LeftoverLocation
    /// The job the item declares, when it is a launchd property list that could be read.
    public let launchJob: LaunchJobDefinition?
    /// How sure the match to an app is, once it was attributed to one.
    public let confidence: LeftoverConfidence

    public init(
        url: URL,
        location: LeftoverLocation,
        launchJob: LaunchJobDefinition? = nil,
        confidence: LeftoverConfidence = .clear
    ) {
        self.url = url
        self.location = location
        self.launchJob = launchJob
        self.confidence = confidence
    }
}
