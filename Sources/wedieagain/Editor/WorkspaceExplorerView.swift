import AppKit
import SwiftUI

struct WorkspaceExplorerView: View {
    let activeFile: URL?
    let palette: CodeEditorPalette
    let workspace: CodeWorkspaceModel
    @AppStorage(CodeEditorConfiguration.workspacePathKey)
    private var workspacePath = ""
    @AppStorage(CodeEditorConfiguration.showHiddenFilesKey)
    private var showHiddenFiles = false
    @State private var entries: [WorkspaceEntry] = []
    @State private var loadError: String?
    @State private var refreshID = 0

    private var workspaceURL: URL? {
        guard !workspacePath.isEmpty else {
            return nil
        }
        return URL(fileURLWithPath: workspacePath, isDirectory: true)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text("EXPLORER")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(0.7)
                    .foregroundStyle(Color(nsColor: palette.muted))
                Spacer()
                Button(action: chooseFolder) {
                    Image(systemName: "folder.badge.plus")
                }
                .help("Open Folder")
                .accessibilityLabel("Open Folder")
                .buttonStyle(.borderless)

                if workspaceURL != nil {
                    Button {
                        if let workspaceURL {
                            WorkspaceExplorerMenu.createFile(
                                in: workspaceURL,
                                workspace: workspace,
                                refresh: refresh
                            )
                        }
                    } label: {
                        Image(systemName: "doc.badge.plus")
                    }
                    .help("New File")
                    .accessibilityLabel("New File")
                    .buttonStyle(.borderless)

                    Button {
                        if let workspaceURL {
                            WorkspaceExplorerMenu.createFolder(in: workspaceURL, refresh: refresh)
                        }
                    } label: {
                        Image(systemName: "folder.badge.plus")
                    }
                    .help("New Folder")
                    .accessibilityLabel("New Folder")
                    .buttonStyle(.borderless)

                    Button {
                        refreshID += 1
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .help("Refresh Explorer")
                    .accessibilityLabel("Refresh Explorer")
                    .buttonStyle(.borderless)

                    Button {
                        workspacePath = ""
                        entries = []
                        loadError = nil
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .help("Close Folder")
                    .accessibilityLabel("Close Folder")
                    .buttonStyle(.borderless)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)

            Rectangle()
                .fill(Color(nsColor: palette.separator))
                .frame(height: 1)

            if let workspaceURL {
                Text(workspaceURL.lastPathComponent)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(nsColor: palette.foreground))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .contextMenu {
                        WorkspaceExplorerMenu.folder(
                            workspaceURL,
                            root: workspaceURL,
                            workspace: workspace,
                            refresh: refresh,
                            canRenameAndDelete: false
                        )
                    }

                if let loadError {
                    ContentUnavailableView(
                        "Could Not Read Folder",
                        systemImage: "exclamationmark.triangle",
                        description: Text(loadError)
                    )
                    .padding(12)
                    .contextMenu {
                        WorkspaceExplorerMenu.empty(
                            in: workspaceURL,
                            workspace: workspace,
                            refresh: refresh
                        )
                    }
                } else if entries.isEmpty {
                    ContentUnavailableView(
                        "No Files",
                        systemImage: "folder",
                        description: Text("This folder is empty.")
                    )
                    .padding(12)
                    .contextMenu {
                        WorkspaceExplorerMenu.empty(
                            in: workspaceURL,
                            workspace: workspace,
                            refresh: refresh
                        )
                    }
                } else {
                    List {
                        ForEach(entries) { entry in
                            WorkspaceExplorerRow(
                                entry: entry,
                                activeFile: activeFile,
                                palette: palette,
                                showHiddenFiles: showHiddenFiles,
                                workspaceRoot: workspaceURL,
                                workspace: workspace,
                                refresh: refresh
                            )
                        }
                    }
                    .listStyle(.sidebar)
                    .scrollContentBackground(.hidden)
                    .id("\(refreshID):\(showHiddenFiles)")
                    .contextMenu {
                        WorkspaceExplorerMenu.empty(
                            in: workspaceURL,
                            workspace: workspace,
                            refresh: refresh
                        )
                    }
                }
            } else {
                ContentUnavailableView(
                    "No Folder Open",
                    systemImage: "folder",
                    description: Text("Open a folder to browse its files.")
                )
                .padding(12)
            }

            Spacer(minLength: 0)
        }
        .background(Color(nsColor: palette.sidebar))
        .contextMenu {
            if let workspaceURL {
                WorkspaceExplorerMenu.empty(
                    in: workspaceURL,
                    workspace: workspace,
                    refresh: refresh
                )
            } else {
                Button("Open Folder...", systemImage: "folder.badge.plus", action: chooseFolder)
            }
        }
        .task(id: "\(workspacePath):\(refreshID):\(showHiddenFiles)") {
            loadWorkspace()
        }
    }

    private func refresh() {
        refreshID += 1
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false

        panel.begin { response in
            guard response == .OK, let url = panel.url else {
                return
            }

            workspacePath = url.path
            refreshID += 1
        }
    }

    private func loadWorkspace() {
        guard let workspaceURL else {
            entries = []
            loadError = nil
            return
        }

        do {
            entries = try WorkspaceEntry.read(contentsOf: workspaceURL, showHiddenFiles: showHiddenFiles)
            loadError = nil
        } catch {
            entries = []
            loadError = error.localizedDescription
        }
    }

}

private struct WorkspaceExplorerRow: View {
    let entry: WorkspaceEntry
    let activeFile: URL?
    let palette: CodeEditorPalette
    let showHiddenFiles: Bool
    let workspaceRoot: URL
    let workspace: CodeWorkspaceModel
    let refresh: () -> Void
    @State private var isExpanded = false
    @State private var children: [WorkspaceEntry]?
    @State private var loadError: String?

    private var isActive: Bool {
        entry.url.standardizedFileURL == activeFile?.standardizedFileURL
    }

    var body: some View {
        if entry.isDirectory {
            DisclosureGroup(isExpanded: $isExpanded) {
                if let loadError {
                    Text(loadError)
                        .font(.caption)
                        .foregroundStyle(Color(nsColor: palette.muted))
                } else if let children, !children.isEmpty {
                    ForEach(children) { child in
                        WorkspaceExplorerRow(
                            entry: child,
                            activeFile: activeFile,
                            palette: palette,
                            showHiddenFiles: showHiddenFiles,
                            workspaceRoot: workspaceRoot,
                            workspace: workspace,
                            refresh: refresh
                        )
                    }
                } else if children != nil {
                    Text("Empty folder")
                        .font(.caption)
                        .foregroundStyle(Color(nsColor: palette.muted))
                }
            } label: {
                Label(entry.name, systemImage: isExpanded ? "folder.fill" : "folder")
                    .lineLimit(1)
            }
            .contextMenu {
                WorkspaceExplorerMenu.folder(
                    entry.url,
                    root: workspaceRoot,
                    workspace: workspace,
                    refresh: refresh
                )
            }
            .onChange(of: isExpanded) { _, expanded in
                if expanded && children == nil {
                    loadChildren()
                }
            }
            .onChange(of: showHiddenFiles) { _, _ in
                if isExpanded {
                    loadChildren()
                } else {
                    children = nil
                }
            }
        } else {
            Button {
                workspace.openFile(entry.url)
            } label: {
                Label(entry.name, systemImage: fileSymbol)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 2)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color(nsColor: isActive ? palette.accent : palette.foreground))
            .listRowBackground(
                isActive ? Color(nsColor: palette.accent).opacity(0.12) : Color.clear
            )
            .contextMenu {
                WorkspaceExplorerMenu.file(
                    entry.url,
                    root: workspaceRoot,
                    workspace: workspace,
                    refresh: refresh
                )
            }
        }
    }

    private var fileSymbol: String {
        switch entry.url.pathExtension.lowercased() {
        case "swift", "rs", "c", "h", "cpp", "go":
            "curlybraces"
        case "json", "yaml", "yml", "toml":
            "curlybraces"
        case "md", "txt", "rst":
            "doc.text"
        default:
            "doc"
        }
    }

    private func loadChildren() {
        do {
            children = try WorkspaceEntry.read(
                contentsOf: entry.url,
                showHiddenFiles: showHiddenFiles
            )
            loadError = nil
        } catch {
            children = []
            loadError = error.localizedDescription
        }
    }
}
