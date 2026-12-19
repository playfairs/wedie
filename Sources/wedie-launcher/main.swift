import Darwin
import Foundation
import wedieMode

@main
enum WedieLauncher {
    static func main() {
        let mode = AppMode.from(arguments: CommandLine.arguments) ?? .selected
        UserDefaults.standard.set(mode.rawValue, forKey: AppMode.preferenceKey)

        let executableURL = Bundle.main.bundleURL
            .appendingPathComponent("Contents/MacOS")
            .appendingPathComponent(mode.executableName)
        let executablePath = executableURL.path

        var arguments = [UnsafeMutablePointer<CChar>?]()
        arguments.append(strdup(executablePath))
        arguments.append(contentsOf: AppMode.forwardedArguments(from: CommandLine.arguments).map {
            strdup($0)
        })
        arguments.append(nil)

        _ = executablePath.withCString { path in
            arguments.withUnsafeMutableBufferPointer { buffer in
                execv(path, buffer.baseAddress)
            }
        }

        fputs("Unable to launch \(mode.title): \(String(cString: strerror(errno)))\n", stderr)
        exit(EXIT_FAILURE)
    }
}
