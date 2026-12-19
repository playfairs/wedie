import AppKit

@MainActor
final class WeDieAgainAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        let autoSaveEnabled =
            UserDefaults.standard.object(forKey: CodeEditorConfiguration.autoSaveKey) as? Bool ?? true
        return CodeWorkspaceRegistry.shared.prepareForTermination(autosaveEnabled: autoSaveEnabled)
            ? .terminateNow
            : .terminateCancel
    }
}
