import AppKit

@MainActor
final class CodeWorkspaceRegistry {
    static let shared = CodeWorkspaceRegistry()

    private let workspaces = NSHashTable<CodeWorkspaceModel>.weakObjects()

    var allWorkspaces: [CodeWorkspaceModel] {
        workspaces.allObjects
    }

    func register(_ workspace: CodeWorkspaceModel) {
        workspaces.add(workspace)
    }

    func prepareForTermination(autosaveEnabled: Bool) -> Bool {
        let currentWorkspaces = allWorkspaces

        if autosaveEnabled {
            for workspace in currentWorkspaces {
                for tab in workspace.tabs where tab.isModified && tab.url != nil {
                    guard workspace.saveSynchronously(tab.id) else {
                        return false
                    }
                }
            }
        }

        let unsavedTabs = currentWorkspaces.flatMap { workspace in
            workspace.tabs
                .filter(\.isModified)
                .map { (workspace, $0) }
        }
        guard !unsavedTabs.isEmpty else {
            return true
        }

        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "You have unsaved files."
        alert.informativeText = "Save your changes before quitting?"
        alert.addButton(withTitle: "Save All")
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Exit Without Saving")

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            for (workspace, tab) in unsavedTabs {
                guard workspace.saveSynchronously(tab.id) else {
                    return false
                }
            }
            return true
        case .alertThirdButtonReturn:
            return true
        default:
            return false
        }
    }
}
