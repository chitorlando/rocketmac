import Foundation
import RocketMacCore
import Testing

struct RunningProcessTests {
    private let vivaldi = URL(filePath: "/Applications/Vivaldi.app")
    private let helper = RunningProcess(
        pid: 42,
        executableURL: URL(filePath: "/Applications/Vivaldi.app/Contents/Frameworks/Vivaldi Helper.app/Contents/MacOS/Vivaldi Helper")
    )

    @Test func isNamedAfterItsExecutable() {
        #expect(helper.name == "Vivaldi Helper")
    }

    @Test func standardizesItsExecutable() {
        let process = RunningProcess(pid: 7, executableURL: URL(filePath: "/Applications/./Notes.app/Contents/MacOS/../MacOS/Notes"))

        #expect(process.executableURL == URL(filePath: "/Applications/Notes.app/Contents/MacOS/Notes"))
    }

    @Test func runsFromInsideTheBundlesThatHoldIt() {
        #expect(helper.runs(fromInside: vivaldi))
        #expect(helper.runs(fromInside: URL(filePath: "/Applications/Vivaldi.app/")))
        #expect(helper.runs(fromInside: URL(filePath: "/Applications/Vivaldi.app/Contents/Frameworks/Vivaldi Helper.app")))
    }

    @Test func doesNotRunFromInsideABundleWhoseNameOnlyStartsTheSame() {
        let snapshots = RunningProcess(pid: 8, executableURL: URL(filePath: "/Applications/Vivaldi.app Snapshots/Contents/MacOS/Vivaldi"))

        #expect(!snapshots.runs(fromInside: vivaldi))
        #expect(!helper.runs(fromInside: URL(filePath: "/Applications/Notes.app")))
    }
}
