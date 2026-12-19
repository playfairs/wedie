import Foundation

struct WorkspaceEntry: Identifiable {
    let url: URL
    let isDirectory: Bool

    var id: String { url.standardizedFileURL.path }
    var name: String { url.lastPathComponent }

    static func read(contentsOf directory: URL, showHiddenFiles: Bool) throws -> [WorkspaceEntry] {
        let options: FileManager.DirectoryEnumerationOptions = showHiddenFiles ? [] : [.skipsHiddenFiles]
        let urls = try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: options
        )

        return try urls.map { url in
            let values = try url.resourceValues(forKeys: [.isDirectoryKey])
            return WorkspaceEntry(url: url, isDirectory: values.isDirectory ?? false)
        }
        .sorted {
            if $0.isDirectory != $1.isDirectory {
                return $0.isDirectory
            }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }
}
