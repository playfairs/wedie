import Foundation

public enum AppMode: String, CaseIterable, Identifiable {
    case wedie
    case wedieagain

    public static let preferenceKey = "selectedApplicationMode"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .wedie:
            "WeDie"
        case .wedieagain:
            "WeDie (Again)"
        }
    }

    public var executableName: String {
        rawValue
    }

    public static var selected: AppMode {
        AppMode(rawValue: UserDefaults.standard.string(forKey: preferenceKey) ?? "") ?? .wedie
    }

    public static func from(arguments: [String]) -> AppMode? {
        guard let argument = arguments.first(where: { $0.hasPrefix("--wedie-mode=") }) else {
            return nil
        }

        return AppMode(rawValue: String(argument.dropFirst("--wedie-mode=".count)))
    }

    public static func forwardedArguments(from arguments: [String]) -> [String] {
        arguments.dropFirst().filter { !$0.hasPrefix("--wedie-mode=") }
    }
}
