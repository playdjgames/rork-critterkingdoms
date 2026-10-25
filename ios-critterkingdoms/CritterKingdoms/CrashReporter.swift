import Foundation
import Darwin

/// Temporary crash catcher: when the app dies, it writes what happened (the error, the last
/// game event, and the call stack) to a file. On the next launch the report is logged and
/// shown on screen so it can be copied, because the crash itself shows no message.
enum CrashReporter {
    nonisolated(unsafe) private static var lastEvent = "app launch"
    nonisolated(unsafe) private static var reportPath = ""

    nonisolated static func install() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        reportPath = dir.appendingPathComponent("last_crash.txt").path

        NSSetUncaughtExceptionHandler { exception in
            let text = "Exception: \(exception.name.rawValue)\nReason: \(exception.reason ?? "none")\nLast event: \(CrashReporter.lastEvent)\n\n" +
                exception.callStackSymbols.joined(separator: "\n")
            CrashReporter.write(text)
        }
        for sig in [SIGABRT, SIGTRAP, SIGSEGV, SIGBUS, SIGILL, SIGFPE] {
            signal(sig) { s in CrashReporter.handleSignal(s) }
        }
        NSLog("crash_reporter installed")
    }

    /// Remember the most recent game event so a crash report says what was happening.
    nonisolated static func note(_ event: String) {
        lastEvent = event
        NSLog("game_event %@", event)
    }

    nonisolated private static func handleSignal(_ sig: Int32) {
        let names: [Int32: String] = [SIGABRT: "SIGABRT", SIGTRAP: "SIGTRAP (Swift runtime error)", SIGSEGV: "SIGSEGV",
                                      SIGBUS: "SIGBUS", SIGILL: "SIGILL", SIGFPE: "SIGFPE"]
        let text = "Signal: \(names[sig] ?? "\(sig)")\nLast event: \(lastEvent)\n\n" +
            Thread.callStackSymbols.joined(separator: "\n")
        write(text)
        signal(sig, SIG_DFL)
        raise(sig)
    }

    nonisolated private static func write(_ text: String) {
        guard !reportPath.isEmpty else { return }
        let fd = open(reportPath, O_WRONLY | O_CREAT | O_TRUNC, 0o644)
        guard fd >= 0 else { return }
        _ = text.withCString { Darwin.write(fd, $0, strlen($0)) }
        close(fd)
    }

    /// Returns (and clears) the report from the previous run, if the app crashed.
    nonisolated static func takeLastReport() -> String? {
        guard !reportPath.isEmpty,
              let text = try? String(contentsOfFile: reportPath, encoding: .utf8),
              !text.isEmpty else { return nil }
        try? FileManager.default.removeItem(atPath: reportPath)
        for line in text.split(separator: "\n").prefix(60) {
            NSLog("crash_report %@", String(line))
        }
        return text
    }
}
