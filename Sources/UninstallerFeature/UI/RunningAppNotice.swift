import RocketMacCore
import RocketMacUI
import SwiftUI

/// Shown on the details of an app that is open or has processes running in the background.
/// It offers to stop the app, alone or before uninstalling it, and to force it to stop when
/// it didn't, which asks first: whatever isn't saved is lost.
struct RunningAppNotice: View {
    let app: InstalledApp
    @ObservedObject var viewModel: UninstallerViewModel
    @State private var isConfirmingForce = false
    @State private var forcedAction = AppStopAction.stop.forced

    private var isOpen: Bool { viewModel.isRunning(app) }
    private var didFail: Bool { viewModel.didFailToStop(app) }
    private var processes: [RunningProcess] { viewModel.backgroundProcesses(of: app) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: symbolName)
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    message
                    if !isOpen, !processes.isEmpty {
                        Text(verbatim: processNames)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .help(Text(verbatim: processNames))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 8) {
                Spacer()
                if viewModel.isStopping(app) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Stopping…", bundle: .module, comment: "Shown while RocketMac waits for an app and its background processes to stop.")
                        .foregroundStyle(.secondary)
                } else {
                    button(for: didFail ? AppStopAction.stop.forced : .stop)
                    button(for: didFail ? AppStopAction.stopAndUninstall.forced : .stopAndUninstall)
                }
            }
        }
        .padding(12)
        .background(tint.opacity(0.10), in: .rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(tint.opacity(0.3), lineWidth: 1))
        .confirmationDialog(
            Text(
                "Force \(app.info.name) to stop?",
                bundle: .module,
                comment: "Title of the dialog that asks before forcing an app and its background processes to stop. The argument is the name of the app."
            ),
            isPresented: $isConfirmingForce
        ) {
            Button(role: .destructive) {
                perform(forcedAction)
            } label: {
                forcedAction.title
            }
        } message: {
            Text(
                "Any changes you haven’t saved in this app will be lost.",
                bundle: .module,
                comment: "Message of the dialog that asks before forcing an app and its background processes to stop."
            )
        }
    }

    /// Runs `action` at once, or asks first when it forces the app to stop.
    private func button(for action: AppStopAction) -> some View {
        Button {
            if action.force {
                forcedAction = action
                isConfirmingForce = true
            } else {
                perform(action)
            }
        } label: {
            action.title
        }
    }

    private func perform(_ action: AppStopAction) {
        Task { await viewModel.perform(action, on: app) }
    }

    private var message: Text {
        switch (isOpen, didFail) {
        case (true, false):
            Text("This app is open. Stop it to uninstall it.", bundle: .module, comment: "Notice shown on the details of a running app.")
        case (true, true):
            Text(
                "This app didn’t stop. It may be waiting for you, for example to save a document. If you force it to stop, the changes you haven’t saved are lost.",
                bundle: .module,
                comment: "Notice shown on the details of an app that is still open after RocketMac asked it to stop."
            )
        case (false, false):
            Text(
                "\(processes.count) processes of this app are running in the background. Stop them so they don’t keep running after you uninstall the app.",
                bundle: .module,
                comment: "Notice shown on the details of an app that isn’t open but has processes running in the background, such as helpers or agents. The argument is how many."
            )
        case (false, true):
            Text(
                "Some processes of this app are still running, or started again. You can force them to stop, or uninstall the app anyway.",
                bundle: .module,
                comment: "Notice shown on the details of an app that isn’t open, when some of its background processes are still running after RocketMac asked them to stop."
            )
        }
    }

    /// The names of the processes, each once, such as “Zoom Helper and zoom-agent”.
    private var processNames: String {
        var seen = Set<String>()
        return processes.map(\.name).filter { seen.insert($0).inserted }.formatted(.list(type: .and))
    }

    private var symbolName: String {
        isOpen || didFail ? "exclamationmark.triangle.fill" : "gearshape.2.fill"
    }

    private var tint: Color {
        if didFail { return .orange }
        return isOpen ? .yellow : .blue
    }
}
