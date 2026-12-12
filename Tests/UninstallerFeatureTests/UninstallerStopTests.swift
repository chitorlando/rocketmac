import Foundation
import RocketMacCore
import Testing
import UninstallerFeature

/// Stopping apps and the processes they run in the background, alone or before uninstalling.
@MainActor
struct UninstallerStopTests {
    private let affinity = InstalledAppFixtures.app("Affinity", size: 400, leftovers: ["affinity-shared": 30, "affinity-own": 20])
    private let affinityCopy = InstalledAppFixtures.app("Affinity", folder: "/home/Applications", size: 400, leftovers: ["affinity-shared": 30])
    private let zoom = InstalledAppFixtures.app("Zoom", size: 900, leftovers: ["zoom-cache": 50])
    private let notes = InstalledAppFixtures.app("Notes", size: 10)

    /// The process of Zoom itself, which runs while it's open.
    private let zoomMain = RunningProcess(pid: 10, executableURL: URL(filePath: "/Applications/Zoom.app/Contents/MacOS/zoom.us"))
    /// An agent Zoom leaves running in the background.
    private let zoomAgent = RunningProcess(
        pid: 11,
        executableURL: URL(filePath: "/Applications/Zoom.app/Contents/Library/LoginItems/ZoomAgent.app/Contents/MacOS/ZoomAgent")
    )
    /// A process of no listed app.
    private let unrelated = RunningProcess(pid: 12, executableURL: URL(filePath: "/usr/local/bin/tool"))

    private let remover = RecordingRemover()

    private func loadedViewModel(runningApps: FakeRunningApps) async -> UninstallerViewModel {
        let apps = [affinity, affinityCopy, zoom, notes]
        let viewModel = UninstallerViewModel(
            scanner: StubAppScanner(events: [.discovered(count: apps.count)] + apps.map { .analyzed($0) }),
            runningApps: runningApps,
            runningProcesses: runningApps,
            uninstaller: TestUninstaller(remover: remover).service
        )
        await viewModel.startLoading().value
        return viewModel
    }

    /// Zoom open, with its agent running.
    private func openZoom() -> FakeRunningApps {
        let runningApps = FakeRunningApps(running: [zoom.info.url])
        runningApps.processes = [zoomMain, zoomAgent, unrelated]
        return runningApps
    }

    /// Zoom closed, with its agent left running.
    private func zoomInTheBackground() -> FakeRunningApps {
        let runningApps = FakeRunningApps()
        runningApps.processes = [zoomAgent, unrelated]
        return runningApps
    }

    // MARK: Background processes

    @Test func showsTheBackgroundProcessesOfAnAppWithoutLockingIt() async {
        let viewModel = await loadedViewModel(runningApps: zoomInTheBackground())

        viewModel.toggle(zoom)

        #expect(viewModel.backgroundProcesses(of: zoom) == [zoomAgent])
        #expect(viewModel.backgroundProcesses(of: notes).isEmpty)
        #expect(!viewModel.isRunning(zoom))
        #expect(viewModel.selectionState(of: zoom) == .all)
    }

    @Test func theProcessesOfAnOpenAppAreNotInTheBackground() async {
        let viewModel = await loadedViewModel(runningApps: openZoom())

        #expect(viewModel.isRunning(zoom))
        #expect(viewModel.backgroundProcesses(of: zoom).isEmpty)
    }

    // MARK: Stopping

    @Test func stoppingAnOpenAppQuitsItBeforeEndingItsProcesses() async {
        let runningApps = openZoom()
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let didStop = await viewModel.stop(zoom)

        #expect(didStop)
        #expect(runningApps.quitRequests == [zoom.info.url])
        #expect(runningApps.stopRequests == [.init(processes: [zoomAgent], force: false)])
        #expect(runningApps.processes == [unrelated])
        #expect(!viewModel.isRunning(zoom))
        #expect(viewModel.backgroundProcesses(of: zoom).isEmpty)
        #expect(!viewModel.didFailToStop(zoom))
    }

    @Test func anAppThatDoesNotQuitKeepsItsProcesses() async {
        let runningApps = openZoom()
        runningApps.quitSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let didStop = await viewModel.stop(zoom)

        #expect(!didStop)
        #expect(runningApps.stopRequests.isEmpty)
        #expect(viewModel.isRunning(zoom))
        #expect(viewModel.didFailToStop(zoom))
        #expect(!viewModel.isStopping(zoom))
    }

    @Test func stoppingAnAppThatIsNotOpenEndsItsBackgroundProcesses() async {
        let runningApps = zoomInTheBackground()
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let didStop = await viewModel.stop(zoom)

        #expect(didStop)
        #expect(runningApps.quitRequests.isEmpty)
        #expect(runningApps.stopRequests == [.init(processes: [zoomAgent], force: false)])
        #expect(viewModel.backgroundProcesses(of: zoom).isEmpty)
        #expect(!viewModel.didFailToStop(zoom))
    }

    @Test func backgroundProcessesThatKeepRunningAreReported() async {
        let runningApps = zoomInTheBackground()
        runningApps.stopSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let didStop = await viewModel.stop(zoom)
        viewModel.toggle(zoom)

        #expect(!didStop)
        #expect(viewModel.didFailToStop(zoom))
        #expect(viewModel.backgroundProcesses(of: zoom) == [zoomAgent])
        #expect(viewModel.selectionState(of: zoom) == .all)
    }

    @Test func forcingEndsTheAppAndItsProcessesWithoutAskingItToQuit() async {
        let runningApps = openZoom()
        runningApps.quitSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let didStop = await viewModel.stop(zoom, force: true)

        #expect(didStop)
        #expect(runningApps.quitRequests.isEmpty)
        #expect(runningApps.stopRequests == [.init(processes: [zoomMain, zoomAgent], force: true)])
        #expect(!viewModel.isRunning(zoom))
        #expect(!viewModel.didFailToStop(zoom))
    }

    @Test func stoppingAgainForgetsThatAnEarlierStopFailed() async {
        let runningApps = openZoom()
        runningApps.quitSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)
        await viewModel.stop(zoom)
        #expect(viewModel.didFailToStop(zoom))

        runningApps.quitSucceeds = true
        await viewModel.stop(zoom)

        #expect(!viewModel.didFailToStop(zoom))
    }

    @Test func loadingAgainForgetsWhatFailedToStop() async {
        let runningApps = openZoom()
        runningApps.quitSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)
        await viewModel.stop(zoom)

        await viewModel.startLoading().value

        #expect(viewModel.isRunning(zoom))
        #expect(!viewModel.didFailToStop(zoom))
    }

    // MARK: Stopping and uninstalling

    @Test func stoppingAndUninstallingSelectsTheAppAndAsksFirst() async {
        let viewModel = await loadedViewModel(runningApps: openZoom())
        viewModel.focusedAppID = notes.id

        let asks = await viewModel.stopAndUninstall(zoom)

        #expect(asks)
        #expect(viewModel.pendingUninstall?.appNames == ["Zoom"])
        #expect(viewModel.selectionState(of: zoom) == .all)
        #expect(viewModel.focusedAppID == zoom.id)
        #expect(viewModel.phase == .browsing)
        #expect(remover.removed.isEmpty)
    }

    @Test func stoppingAndUninstallingAsksAboutTheRestOfTheSelectionToo() async {
        let viewModel = await loadedViewModel(runningApps: openZoom())
        viewModel.toggle(notes)

        await viewModel.stopAndUninstall(zoom)

        #expect(Set(viewModel.pendingUninstall?.appNames ?? []) == ["Notes", "Zoom"])
    }

    @Test func stoppingAndUninstallingLeavesSharedLeftoversUnselected() async throws {
        let runningApps = FakeRunningApps(running: [affinity.info.url])
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let shared = try #require(affinity.leftovers.first { $0.item.name == "affinity-shared" })

        await viewModel.stopAndUninstall(affinity)

        #expect(viewModel.selection.contains(affinity.bundle))
        #expect(!viewModel.selection.contains(shared.item))
        #expect(viewModel.pendingUninstall?.appNames == ["Affinity"])
    }

    @Test func anAppThatDoesNotStopIsNotOfferedForUninstalling() async {
        let runningApps = openZoom()
        runningApps.quitSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let asks = await viewModel.stopAndUninstall(zoom)

        #expect(!asks)
        #expect(viewModel.pendingUninstall == nil)
        #expect(!viewModel.selection.contains(zoom.bundle))
        #expect(viewModel.didFailToStop(zoom))
    }

    @Test func forcingTheStopLetsTheAppBeUninstalled() async {
        let runningApps = openZoom()
        runningApps.quitSucceeds = false
        let viewModel = await loadedViewModel(runningApps: runningApps)

        let asks = await viewModel.stopAndUninstall(zoom, force: true)

        #expect(asks)
        #expect(viewModel.pendingUninstall?.appNames == ["Zoom"])
    }
}
