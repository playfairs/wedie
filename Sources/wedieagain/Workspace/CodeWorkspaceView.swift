import SwiftUI

struct CodeWorkspaceView: View {
    @StateObject private var workspace = CodeWorkspaceModel()

    private var source: Binding<String> {
        Binding(
            get: { workspace.selectedTab?.source ?? "" },
            set: { workspace.updateSource($0) }
        )
    }

    private var languageOverride: Binding<CodeLanguage?> {
        Binding(
            get: { workspace.selectedTab?.languageOverride },
            set: { workspace.updateLanguageOverride($0) }
        )
    }

    private var selectedRange: Binding<NSRange> {
        Binding(
            get: { workspace.selectedTab?.selectedRange ?? NSRange(location: 0, length: 0) },
            set: { workspace.updateSelection($0) }
        )
    }

    private var scrollFraction: Binding<CGFloat> {
        let tabID = workspace.selectedTabID
        return Binding(
            get: { workspace.tabs.first(where: { $0.id == tabID })?.scrollFraction ?? 0 },
            set: { workspace.updateScrollFraction($0, for: tabID) }
        )
    }

    var body: some View {
        CodeEditorView(
            documentID: workspace.selectedTabID,
            source: source,
            languageOverride: languageOverride,
            selectedRange: selectedRange,
            scrollFraction: scrollFraction,
            fileURL: workspace.selectedTab?.url,
            workspace: workspace
        )
        .focusedSceneValue(\.codeWorkspace, workspace)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(5))
                guard !Task.isCancelled else {
                    break
                }
                workspace.autosaveModifiedFiles()
            }
        }
    }
}

private struct CodeWorkspaceModelKey: FocusedValueKey {
    typealias Value = CodeWorkspaceModel
}

extension FocusedValues {
    var codeWorkspace: CodeWorkspaceModel? {
        get { self[CodeWorkspaceModelKey.self] }
        set { self[CodeWorkspaceModelKey.self] = newValue }
    }
}
