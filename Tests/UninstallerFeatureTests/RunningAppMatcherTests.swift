import Foundation
import RocketMacCore
import Testing
@testable import UninstallerFeature

struct RunningAppMatcherTests {
    private let zoom = InstalledAppFixtures.app("Zoom")
    private let notes = InstalledAppFixtures.app("Notes")
    /// A second copy of Zoom, with the same bundle identifier.
    private let zoomCopy = InstalledAppFixtures.app("Zoom", folder: "/home/Downloads")
    /// Where the system runs a quarantined app from.
    private let translocated = URL(filePath: "/private/var/folders/xy/T/AppTranslocation/1A2B/d/Zoom.app")

    private func running(_ app: InstalledApp) -> RunningApp {
        RunningApp(url: app.id.standardizedFileURL, bundleID: app.info.bundleID)
    }

    @Test func anAppRunningFromItsBundleIsRunning() {
        let matcher = RunningAppMatcher(runningApps: [running(zoom)], listedApps: [zoom, notes])

        #expect(matcher.isRunning(zoom))
        #expect(!matcher.isRunning(notes))
        #expect(matcher.instancesElsewhere(of: zoom).isEmpty)
    }

    @Test func anAppRunningFromAnotherPlaceIsRunning() {
        let instance = RunningApp(url: translocated, bundleID: "com.example.zoom")
        let matcher = RunningAppMatcher(runningApps: [instance], listedApps: [zoom, notes])

        #expect(matcher.isRunning(zoom))
        #expect(!matcher.isRunning(notes))
        #expect(matcher.instancesElsewhere(of: zoom) == [translocated])
    }

    @Test func everyCopyIsRunningWhenNothingTellsWhichOneIs() {
        let instance = RunningApp(url: translocated, bundleID: "com.example.zoom")
        let matcher = RunningAppMatcher(runningApps: [instance], listedApps: [zoom, zoomCopy])

        #expect(matcher.isRunning(zoom))
        #expect(matcher.isRunning(zoomCopy))
    }

    @Test func onlyTheCopyThatRunsFromItsBundleIsRunning() {
        let matcher = RunningAppMatcher(runningApps: [running(zoom)], listedApps: [zoom, zoomCopy])

        #expect(matcher.isRunning(zoom))
        #expect(!matcher.isRunning(zoomCopy))
    }

    @Test func bundleIdentifiersMatchWhateverTheirCase() {
        let instance = RunningApp(url: translocated, bundleID: "com.Example.ZOOM")
        let matcher = RunningAppMatcher(runningApps: [instance], listedApps: [zoom])

        #expect(matcher.isRunning(zoom))
    }

    @Test func aRunningAppWithoutBundleIdentifierOnlyMatchesByURL() {
        let unidentified = [RunningApp(url: translocated, bundleID: nil), RunningApp(url: notes.id, bundleID: nil)]
        let matcher = RunningAppMatcher(runningApps: unidentified, listedApps: [zoom, notes])

        #expect(!matcher.isRunning(zoom))
        #expect(matcher.isRunning(notes))
    }

    @Test func nothingIsRunningWithoutRunningApps() {
        let matcher = RunningAppMatcher(runningApps: [], listedApps: [zoom, notes])

        #expect(!matcher.isRunning(zoom))
        #expect(!matcher.isRunning(notes))
    }

    // MARK: Processes

    private func process(_ pid: Int32, at path: String) -> RunningProcess {
        RunningProcess(pid: pid, executableURL: URL(filePath: path))
    }

    @Test func theProcessesInsideAnAppBelongToIt() {
        let main = process(1, at: "/Applications/Zoom.app/Contents/MacOS/zoom.us")
        let helper = process(2, at: "/Applications/Zoom.app/Contents/Frameworks/ZoomHelper.app/Contents/MacOS/ZoomHelper")
        let other = process(3, at: "/usr/libexec/other")
        let matcher = RunningAppMatcher(runningApps: [], processes: [main, helper, other], listedApps: [zoom, notes])

        #expect(matcher.processes(of: zoom) == [main, helper])
        #expect(matcher.processes(of: notes).isEmpty)
    }

    @Test func backgroundProcessesDoNotMakeAnAppOpen() {
        let agent = process(1, at: "/Applications/Zoom.app/Contents/Library/LoginItems/ZoomAgent.app/Contents/MacOS/ZoomAgent")
        let matcher = RunningAppMatcher(runningApps: [], processes: [agent], listedApps: [zoom])

        #expect(!matcher.isRunning(zoom))
        #expect(matcher.processes(of: zoom) == [agent])
    }

    @Test func theProcessesOfEachCopyStayApart() {
        let fromCopy = process(1, at: "/home/Downloads/Zoom.app/Contents/MacOS/zoom.us")
        let matcher = RunningAppMatcher(runningApps: [], processes: [fromCopy], listedApps: [zoom, zoomCopy])

        #expect(matcher.processes(of: zoom).isEmpty)
        #expect(matcher.processes(of: zoomCopy) == [fromCopy])
    }

    @Test func theProcessesOfAnAppRunningFromAnotherPlaceBelongToIt() {
        let instance = RunningApp(url: translocated, bundleID: "com.example.zoom")
        let main = process(1, at: translocated.path + "/Contents/MacOS/zoom.us")
        let matcher = RunningAppMatcher(runningApps: [instance], processes: [main], listedApps: [zoom, notes])

        #expect(matcher.processes(of: zoom) == [main])
        #expect(matcher.processes(of: notes).isEmpty)
    }

    @Test func aFolderWhoseNameOnlyStartsLikeAnAppHoldsNoneOfItsProcesses() {
        let lookalike = process(1, at: "/Applications/Zoom.app Backup/Contents/MacOS/zoom.us")
        let matcher = RunningAppMatcher(runningApps: [], processes: [lookalike], listedApps: [zoom])

        #expect(matcher.processes(of: zoom).isEmpty)
    }
}
