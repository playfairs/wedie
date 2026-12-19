import AppKit
import Combine
import UniformTypeIdentifiers

struct CodeTab: Identifiable {
    let id: UUID
    var url: URL?
    var source: String
    var savedSource: String
    var languageOverride: CodeLanguage?
    var selectedRange: NSRange
    var scrollFraction: CGFloat

    var isModified: Bool { source != savedSource }
    var title: String { url?.lastPathComponent ?? "Untitled" }

    init(
        id: UUID = UUID(),
        url: URL? = nil,
        source: String = "",
        savedSource: String = "",
        languageOverride: CodeLanguage? = nil,
        selectedRange: NSRange = NSRange(location: 0, length: 0),
        scrollFraction: CGFloat = 0
    ) {
        self.id = id
        self.url = url
        self.source = source
        self.savedSource = savedSource
        self.languageOverride = languageOverride
        self.selectedRange = selectedRange
        self.scrollFraction = scrollFraction
    }

    var isEmptyUntitled: Bool {
        url == nil && source.isEmpty && savedSource.isEmpty
    }
}

@MainActor
final class CodeWorkspaceModel: ObservableObject {
    @Published private(set) var tabs: [CodeTab]
    @Published private(set) var selectedTabID: UUID

    init() {
        let initialTab = CodeTab()
        tabs = [initialTab]
        selectedTabID = initialTab.id
        CodeWorkspaceRegistry.shared.register(self)
    }

    var selectedTab: CodeTab? {
        tabs.first { $0.id == selectedTabID }
    }

    func selectTab(_ id: UUID) {
        guard tabs.contains(where: { $0.id == id }) else {
            return
        }
        selectedTabID = id
    }

    func selectNextTab() {
        selectTab(offset: 1)
    }

    func selectPreviousTab() {
        selectTab(offset: -1)
    }

    func newTab() {
        let tab = CodeTab()
        tabs.append(tab)
        selectedTabID = tab.id
    }

    func updateSource(_ source: String) {
        guard let index = tabs.firstIndex(where: { $0.id == selectedTabID }) else {
            return
        }
        tabs[index].source = source
    }

    func updateLanguageOverride(_ language: CodeLanguage?) {
        guard let index = tabs.firstIndex(where: { $0.id == selectedTabID }) else {
            return
        }
        tabs[index].languageOverride = language
    }

    func updateSelection(_ selectedRange: NSRange) {
        guard let index = tabs.firstIndex(where: { $0.id == selectedTabID }) else {
            return
        }
        tabs[index].selectedRange = selectedRange
    }

    func updateScrollFraction(_ scrollFraction: CGFloat, for id: UUID) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else {
            return
        }
        tabs[index].scrollFraction = min(max(scrollFraction, 0), 1)
    }

    func updateOpenTabURLs(afterMovingFrom source: URL, to destination: URL) {
        let sourcePath = source.standardizedFileURL.path
        let destinationPath = destination.standardizedFileURL.path

        for index in tabs.indices {
            guard let url = tabs[index].url else {
                continue
            }
            let path = url.standardizedFileURL.path
            guard path == sourcePath || path.hasPrefix(sourcePath + "/") else {
                continue
            }
            let suffix = String(path.dropFirst(sourcePath.count))
            tabs[index].url = URL(fileURLWithPath: destinationPath + suffix)
        }
    }

    func prepareForDelete(at url: URL) -> Bool {
        let affectedTabs = tabs.filter { tab in
            guard let tabURL = tab.url else {
                return false
            }
            return isSameOrDescendant(tabURL, of: url)
        }

        for tab in affectedTabs where tab.isModified {
            let alert = NSAlert()
            alert.messageText = "Save changes to \(tab.title) before deleting?"
            alert.informativeText = "The file will be moved to the Trash."
            alert.addButton(withTitle: "Save")
            alert.addButton(withTitle: "Discard")
            alert.addButton(withTitle: "Cancel")

            switch alert.runModal() {
            case .alertFirstButtonReturn:
                guard saveSynchronously(tab.id) else {
                    return false
                }
            case .alertSecondButtonReturn:
                continue
            default:
                return false
            }
        }
        return true
    }

    func removeOpenTabs(at url: URL) {
        let oldSelectedIndex = tabs.firstIndex(where: { $0.id == selectedTabID }) ?? 0
        let selectedTabIsRemoved = tabs
            .first(where: { $0.id == selectedTabID })
            .flatMap { $0.url }
            .map { isSameOrDescendant($0, of: url) } ?? false

        tabs.removeAll { tab in
            guard let tabURL = tab.url else {
                return false
            }
            return isSameOrDescendant(tabURL, of: url)
        }

        if tabs.isEmpty {
            let tab = CodeTab()
            tabs = [tab]
            selectedTabID = tab.id
        } else if selectedTabIsRemoved {
            selectedTabID = tabs[min(oldSelectedIndex, tabs.count - 1)].id
        }
    }

    func openFilesPanel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.sourceCode, .plainText]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.begin { [weak self] response in
            guard response == .OK else {
                return
            }
            self?.openFiles(at: panel.urls)
        }
    }

    func openFolderPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.begin { response in
            guard response == .OK, let url = panel.url else {
                return
            }
            UserDefaults.standard.set(url.path, forKey: CodeEditorConfiguration.workspacePathKey)
        }
    }

    func openFiles(at urls: [URL]) {
        urls.forEach(openFile)
    }

    func openFile(_ url: URL) {
        let standardizedURL = url.standardizedFileURL
        if let existingTab = tabs.first(where: { $0.url?.standardizedFileURL == standardizedURL }) {
            selectedTabID = existingTab.id
            return
        }

        do {
            let source = try String(contentsOf: url, encoding: .utf8)
            let tab = CodeTab(url: url, source: source, savedSource: source)
            if let emptyIndex = tabs.firstIndex(where: \.isEmptyUntitled) {
                tabs[emptyIndex] = tab
            } else {
                tabs.append(tab)
            }
            selectedTabID = tab.id
        } catch {
            _ = NSApp.presentError(error)
        }
    }

    func saveActive() {
        saveTab(selectedTabID)
    }

    func saveAsActive() {
        presentSavePanel(for: selectedTabID)
    }

    func saveAllModified() {
        let modifiedTabIDs = tabs.filter(\.isModified).map(\.id)
        saveModifiedTabs(modifiedTabIDs, at: 0)
    }

    func autosaveModifiedFiles() {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: CodeEditorConfiguration.autoSaveKey) as? Bool ?? true else {
            return
        }

        for tab in tabs where tab.isModified && tab.url != nil {
            saveTab(tab.id)
        }
    }

    func closeTab(_ id: UUID) {
        guard let tab = tabs.first(where: { $0.id == id }) else {
            return
        }

        if tab.isModified {
            let alert = NSAlert()
            alert.messageText = "Save changes to \(tab.title)?"
            alert.informativeText = "Your changes will be lost if you close this tab without saving."
            alert.addButton(withTitle: "Save")
            alert.addButton(withTitle: "Discard")
            alert.addButton(withTitle: "Cancel")

            switch alert.runModal() {
            case .alertFirstButtonReturn:
                saveTab(id) { [weak self] saved in
                    if saved {
                        self?.removeTab(id)
                    }
                }
                return
            case .alertSecondButtonReturn:
                break
            default:
                return
            }
        }

        removeTab(id)
    }

    private func selectTab(offset: Int) {
        guard tabs.count > 1, let index = tabs.firstIndex(where: { $0.id == selectedTabID }) else {
            return
        }
        let nextIndex = (index + offset + tabs.count) % tabs.count
        selectedTabID = tabs[nextIndex].id
    }

    private func saveTab(_ id: UUID, completion: ((Bool) -> Void)? = nil) {
        guard let tab = tabs.first(where: { $0.id == id }) else {
            completion?(false)
            return
        }

        guard let url = tab.url else {
            presentSavePanel(for: id, completion: completion)
            return
        }

        do {
            try tab.source.write(to: url, atomically: true, encoding: .utf8)
            updateSavedSource(tab.source, for: id, url: url)
            completion?(true)
        } catch {
            _ = NSApp.presentError(error)
            completion?(false)
        }
    }

    func saveSynchronously(_ id: UUID) -> Bool {
        guard let tab = tabs.first(where: { $0.id == id }) else {
            return false
        }

        let url: URL
        if let tabURL = tab.url {
            url = tabURL
        } else {
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.sourceCode, .plainText]
            panel.nameFieldStringValue = "Untitled.swift"
            guard panel.runModal() == .OK, let selectedURL = panel.url else {
                return false
            }
            url = selectedURL
        }

        do {
            try tab.source.write(to: url, atomically: true, encoding: .utf8)
            updateSavedSource(tab.source, for: id, url: url)
            return true
        } catch {
            _ = NSApp.presentError(error)
            return false
        }
    }

    private func saveModifiedTabs(_ ids: [UUID], at index: Int) {
        guard index < ids.count else {
            return
        }

        saveTab(ids[index]) { [weak self] saved in
            guard saved else {
                return
            }
            DispatchQueue.main.async {
                self?.saveModifiedTabs(ids, at: index + 1)
            }
        }
    }

    private func presentSavePanel(
        for id: UUID,
        completion: ((Bool) -> Void)? = nil
    ) {
        guard let tab = tabs.first(where: { $0.id == id }) else {
            completion?(false)
            return
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.sourceCode, .plainText]
        panel.nameFieldStringValue = tab.url?.lastPathComponent ?? "Untitled.swift"
        panel.directoryURL = tab.url?.deletingLastPathComponent()
        panel.begin { [weak self] response in
            guard let self, response == .OK, let url = panel.url else {
                completion?(false)
                return
            }
            do {
                guard let currentTab = self.tabs.first(where: { $0.id == id }) else {
                    completion?(false)
                    return
                }
                try currentTab.source.write(to: url, atomically: true, encoding: .utf8)
                self.updateSavedSource(currentTab.source, for: id, url: url)
                completion?(true)
            } catch {
                _ = NSApp.presentError(error)
                completion?(false)
            }
        }
    }

    private func updateSavedSource(_ source: String, for id: UUID, url: URL) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else {
            return
        }
        tabs[index].url = url
        tabs[index].savedSource = source
    }

    private func removeTab(_ id: UUID) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else {
            return
        }

        if tabs.count == 1 {
            let tab = CodeTab()
            tabs = [tab]
            selectedTabID = tab.id
            return
        }

        tabs.remove(at: index)
        if selectedTabID == id {
            selectedTabID = tabs[min(index, tabs.count - 1)].id
        }
    }

    private func isSameOrDescendant(_ item: URL, of parent: URL) -> Bool {
        let itemPath = item.standardizedFileURL.path
        let parentPath = parent.standardizedFileURL.path
        return itemPath == parentPath || itemPath.hasPrefix(parentPath + "/")
    }
}
