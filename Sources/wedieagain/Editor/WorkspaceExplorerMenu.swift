import AppKit
import SwiftUI

enum WorkspaceExplorerMenu {
    @MainActor
    @ViewBuilder
    static func file(
        _ url: URL,
        root: URL,
        workspace: CodeWorkspaceModel,
        refresh: @escaping () -> Void
    ) -> some View {
        Button("Open", systemImage: "doc.text") {
            workspace.openFile(url)
        }
        Divider()
        Button("Reveal in Finder", systemImage: "arrow.up.forward.app") {
            reveal(url)
        }
        Button("Copy Path", systemImage: "doc.on.doc") {
            copy(url.path)
        }
        Button("Copy Relative Path", systemImage: "link") {
            copy(relativePath(for: url, from: root))
        }
        Divider()
        Button("Rename...", systemImage: "pencil") {
            rename(url, workspace: workspace, refresh: refresh)
        }
        Button(role: .destructive) {
            delete(url, workspace: workspace, refresh: refresh)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    @MainActor
    @ViewBuilder
    static func folder(
        _ url: URL,
        root: URL,
        workspace: CodeWorkspaceModel,
        refresh: @escaping () -> Void,
        canRenameAndDelete: Bool = true
    ) -> some View {
        Button("New File...", systemImage: "doc.badge.plus") {
            createFile(in: url, workspace: workspace, refresh: refresh)
        }
        Button("New Folder...", systemImage: "folder.badge.plus") {
            createFolder(in: url, refresh: refresh)
        }
        Divider()
        Button("Reveal in Finder", systemImage: "arrow.up.forward.app") {
            reveal(url)
        }
        Button("Copy Path", systemImage: "doc.on.doc") {
            copy(url.path)
        }
        Button("Copy Relative Path", systemImage: "link") {
            copy(relativePath(for: url, from: root))
        }
        if canRenameAndDelete {
            Divider()
            Button("Rename...", systemImage: "pencil") {
                rename(url, workspace: workspace, refresh: refresh)
            }
            Button(role: .destructive) {
                delete(url, workspace: workspace, refresh: refresh)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    @MainActor
    @ViewBuilder
    static func empty(
        in directory: URL,
        workspace: CodeWorkspaceModel,
        refresh: @escaping () -> Void
    ) -> some View {
        Button("New File...", systemImage: "doc.badge.plus") {
            createFile(in: directory, workspace: workspace, refresh: refresh)
        }
        Button("New Folder...", systemImage: "folder.badge.plus") {
            createFolder(in: directory, refresh: refresh)
        }
        Divider()
        Button("Refresh Explorer", systemImage: "arrow.clockwise", action: refresh)
    }

    @MainActor
    static func createFile(
        in directory: URL,
        workspace: CodeWorkspaceModel,
        refresh: @escaping () -> Void
    ) {
        let panel = NSSavePanel()
        panel.directoryURL = directory
        panel.nameFieldStringValue = "Untitled.swift"
        panel.allowedContentTypes = [.sourceCode, .plainText]

        panel.begin { response in
            guard response == .OK, let url = panel.url else {
                return
            }
            do {
                try Data().write(to: url, options: .withoutOverwriting)
                refresh()
                workspace.openFile(url)
            } catch {
                _ = NSApp.presentError(error)
            }
        }
    }

    @MainActor
    static func createFolder(in directory: URL, refresh: @escaping () -> Void) {
        let alert = NSAlert()
        alert.messageText = "Create a New Folder"
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")
        let nameField = NSTextField(string: "New Folder")
        nameField.frame = NSRect(x: 0, y: 0, width: 240, height: 24)
        alert.accessoryView = nameField

        guard alert.runModal() == .alertFirstButtonReturn else {
            return
        }
        let name = nameField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !name.contains("/") else {
            presentInvalidNameError()
            return
        }

        do {
            try FileManager.default.createDirectory(
                at: directory.appendingPathComponent(name, isDirectory: true),
                withIntermediateDirectories: false
            )
            refresh()
        } catch {
            _ = NSApp.presentError(error)
        }
    }

    @MainActor
    private static func rename(
        _ url: URL,
        workspace: CodeWorkspaceModel,
        refresh: @escaping () -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = "Rename “\(url.lastPathComponent)”"
        alert.addButton(withTitle: "Rename")
        alert.addButton(withTitle: "Cancel")
        let nameField = NSTextField(string: url.lastPathComponent)
        nameField.frame = NSRect(x: 0, y: 0, width: 280, height: 24)
        alert.accessoryView = nameField

        guard alert.runModal() == .alertFirstButtonReturn else {
            return
        }
        let name = nameField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !name.contains("/") else {
            presentInvalidNameError()
            return
        }

        let destination = url.deletingLastPathComponent().appendingPathComponent(name)
        guard destination.standardizedFileURL != url.standardizedFileURL else {
            return
        }

        do {
            try FileManager.default.moveItem(at: url, to: destination)
            workspace.updateOpenTabURLs(afterMovingFrom: url, to: destination)
            refresh()
        } catch {
            _ = NSApp.presentError(error)
        }
    }

    @MainActor
    private static func delete(
        _ url: URL,
        workspace: CodeWorkspaceModel,
        refresh: @escaping () -> Void
    ) {
        guard workspace.prepareForDelete(at: url) else {
            return
        }

        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "Move “\(url.lastPathComponent)” to the Trash?"
        alert.addButton(withTitle: "Move to Trash")
        alert.addButton(withTitle: "Cancel")
        guard alert.runModal() == .alertFirstButtonReturn else {
            return
        }

        do {
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
            workspace.removeOpenTabs(at: url)
            refresh()
        } catch {
            _ = NSApp.presentError(error)
        }
    }

    private static func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    private static func copy(_ string: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(string, forType: .string)
    }

    private static func relativePath(for url: URL, from root: URL) -> String {
        let rootPath = root.standardizedFileURL.path
        let itemPath = url.standardizedFileURL.path
        guard itemPath.hasPrefix(rootPath + "/") else {
            return url.lastPathComponent
        }
        return String(itemPath.dropFirst(rootPath.count + 1))
    }

    private static func presentInvalidNameError() {
        let error = NSError(
            domain: NSCocoaErrorDomain,
            code: NSFileWriteInvalidFileNameError,
            userInfo: [NSLocalizedDescriptionKey: "Enter a valid file or folder name."]
        )
        _ = NSApp.presentError(error)
    }
}
