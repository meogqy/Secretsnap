import Foundation
import OSLog

// MARK: - Categories

enum AppLogCategory: String, Sendable {
    case general = "General"
    case importExport = "ImportExport"
    case subscription = "Subscription"
    case security = "Security"
    case shareExtension = "ShareExtension"
    case uiTest = "UITest"
    case localization = "Localization"
}

// MARK: - Levels

enum AppLogLevel: Int, Sendable, Comparable {
    case debug = 0
    case info = 1
    case notice = 2
    case warning = 3
    case error = 4
    case fault = 5

    static func < (lhs: AppLogLevel, rhs: AppLogLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - App logger

/// Unified logging for SecretSnap. Uses `OSLog` for structured output and, in
/// Debug builds, mirrors messages to stderr so they stay visible in Xcode
/// while `ConsoleNoiseFilter` suppresses repetitive system noise.
enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.secretsnap.app"

    /// Override with `SECRETSNAP_LOG_LEVEL=debug|info|notice|warning|error|fault`.
    static var minimumLevel: AppLogLevel = {
        if let raw = ProcessInfo.processInfo.environment["SECRETSNAP_LOG_LEVEL"],
           let level = AppLogLevel(env: raw) {
            return level
        }
        #if DEBUG
        return .debug
        #else
        return .notice
        #endif
    }()

    static func debug(
        _ message: String,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        log(message, level: .debug, category: category, file: file, function: function, line: line)
    }

    static func info(
        _ message: String,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        log(message, level: .info, category: category, file: file, function: function, line: line)
    }

    static func notice(
        _ message: String,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        log(message, level: .notice, category: category, file: file, function: function, line: line)
    }

    static func warning(
        _ message: String,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        log(message, level: .warning, category: category, file: file, function: function, line: line)
    }

    static func error(
        _ message: String,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        log(message, level: .error, category: category, file: file, function: function, line: line)
    }

    static func fault(
        _ message: String,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        log(message, level: .fault, category: category, file: file, function: function, line: line)
    }

    static func log(
        _ message: String,
        level: AppLogLevel = .info,
        category: AppLogCategory = .general,
        file: StaticString = #file,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        guard level >= minimumLevel else { return }

        let logger = Logger(subsystem: subsystem, category: category.rawValue)
        switch level {
        case .debug:
            logger.debug("\(message, privacy: .public)")
        case .info:
            logger.info("\(message, privacy: .public)")
        case .notice:
            logger.notice("\(message, privacy: .public)")
        case .warning:
            logger.warning("\(message, privacy: .public)")
        case .error:
            logger.error("\(message, privacy: .public)")
        case .fault:
            logger.fault("\(message, privacy: .public)")
        }

        #if DEBUG
        let location = "\(URL(fileURLWithPath: "\(file)").lastPathComponent):\(line)"
        let formatted = "[SecretSnap][\(category.rawValue)][\(level.label)] \(message) (\(location))\n"
        ConsoleNoiseFilter.writeAppLog(formatted)
        #else
        _ = function
        #endif
    }

    private static func logger(for category: AppLogCategory) -> Logger {
        Logger(subsystem: subsystem, category: category.rawValue)
    }
}

private extension AppLogLevel {
    var label: String {
        switch self {
        case .debug: return "debug"
        case .info: return "info"
        case .notice: return "notice"
        case .warning: return "warning"
        case .error: return "error"
        case .fault: return "fault"
        }
    }

    init?(env: String) {
        switch env.lowercased() {
        case "debug": self = .debug
        case "info": self = .info
        case "notice": self = .notice
        case "warning", "warn": self = .warning
        case "error": self = .error
        case "fault": self = .fault
        default: return nil
        }
    }
}
