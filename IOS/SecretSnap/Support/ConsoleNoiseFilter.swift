import Foundation

#if DEBUG
import Darwin

// MARK: - Debug console noise filter
//
// Intercepts stderr in Debug builds and drops repetitive system/framework lines
// documented in docs/KNOWN_CONSOLE_LOGS.md. Application logs written through
// `AppLogger` bypass this filter. RevenueCat and crash signatures always pass
// through.

enum ConsoleNoiseFilter {
    private static let lock = NSLock()
    private static var installed = false
    private static var originalStderr: Int32 = -1

    /// Install before any framework initialization when possible (`SecretSnapApp.init`).
    static func installIfNeeded() {
        lock.lock()
        defer { lock.unlock() }
        guard !installed else { return }
        guard ProcessInfo.processInfo.environment["LUBAN_DISABLE_CONSOLE_FILTER"] != "1" else { return }

        originalStderr = dup(STDERR_FILENO)
        guard originalStderr >= 0 else { return }

        var pipeFD: [Int32] = [0, 0]
        guard pipe(&pipeFD) == 0 else { return }

        let readFD = pipeFD[0]
        let writeFD = pipeFD[1]
        guard dup2(writeFD, STDERR_FILENO) >= 0 else { return }
        close(writeFD)
        installed = true

        Thread.detachNewThread {
            drain(readFD: readFD)
        }
    }

    /// Writes application logs directly to the original stderr stream.
    static func writeAppLog(_ message: String) {
        lock.lock()
        let fd = originalStderr
        lock.unlock()

        guard fd >= 0 else {
            fputs(message, stderr)
            return
        }

        message.withCString { cString in
            _ = write(fd, cString, strlen(cString))
        }
    }

    // MARK: - Drain loop

    private static func drain(readFD: Int32) {
        let handle = FileHandle(fileDescriptor: readFD, closeOnDealloc: true)
        var buffer = Data()

        while true {
            let chunk = handle.readData(ofLength: 4096)
            if chunk.isEmpty { break }
            buffer.append(chunk)

            while let newlineIndex = buffer.firstIndex(of: 0x0A) {
                let lineData = buffer[..<newlineIndex]
                buffer.removeSubrange(buffer.startIndex...newlineIndex)

                guard let line = String(data: lineData, encoding: .utf8) else { continue }
                let output = line + "\n"
                if !shouldSuppress(output) {
                    writePassthrough(output)
                }
            }
        }

        if !buffer.isEmpty, let tail = String(data: buffer, encoding: .utf8) {
            let output = tail.hasSuffix("\n") ? tail : tail + "\n"
            if !shouldSuppress(output) {
                writePassthrough(output)
            }
        }
    }

    private static func writePassthrough(_ message: String) {
        lock.lock()
        let fd = originalStderr
        lock.unlock()
        guard fd >= 0 else { return }

        message.withCString { cString in
            _ = write(fd, cString, strlen(cString))
        }
    }

    // MARK: - Classification

    /// Lines that must never be dropped — crashes, app logs, RevenueCat, assertions.
    private static let passthroughSubstrings: [String] = [
        "[SecretSnap]",
        "SecretSnap:",
        "SecretSnapShare:",
        "RevenueCat",
        "[Purchases]",
        "Purchases/",
        "fatal error:",
        "Fatal error:",
        "Assertion failed:",
        "Precondition failed:",
        "Swift runtime failure",
        "Terminating app due to",
        "SIGABRT",
        "SIGSEGV",
        "EXC_BAD",
        "EXC_CRASH",
        "Crashlytics",
        "libc++abi:",
        "dyld:",
        "Thread ",
        "Backtrace",
    ]

    /// Repetitive benign system/framework noise (see KNOWN_CONSOLE_LOGS.md).
    private static let suppressedSubstrings: [String] = [
        "com.apple.CoreMotion.plist",
        "CoreMotion.plist",
        "Managed Preferences/mobile/com.apple.CoreMotion",
        "RTIInputSystemClient",
        "perform input operation requires a valid sessionID",
        "Snapshotting a view",
        "snapshotting a view",
        "has no underlying renderer",
        "deny(1) file-test-existence /private/etc/localtime",
        "deny file-test-existence /private/etc/localtime",
        "Result accumulator timeout:",
        "Player was not running",
        "CoreHaptics",
        "CHHaptic",
        "Unable to open mach-O at path:",
        "default connection to launchservicesd",
        "LaunchServices: store",
    ]

    private static func shouldSuppress(_ line: String) -> Bool {
        if passthroughSubstrings.contains(where: { line.contains($0) }) {
            return false
        }
        return suppressedSubstrings.contains(where: { line.localizedCaseInsensitiveContains($0) })
    }
}

#else

enum ConsoleNoiseFilter {
    static func installIfNeeded() {}
    static func writeAppLog(_ message: String) {
        fputs(message, stderr)
    }
}

#endif
