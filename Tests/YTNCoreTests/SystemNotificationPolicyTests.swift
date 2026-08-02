import UserNotifications
import YTNNotifications

func systemNotificationPolicyTests() throws {
    let options = SystemNotificationPolicy.foregroundOptions
    try expect(options.contains(.banner), "shows a banner while the app is in the foreground")
    try expect(options.contains(.sound), "plays a sound while the app is in the foreground")
    try expect(SystemNotificationPolicy.shouldUseCompatibleFallback(for: .denied), "recovers installations denied by macOS after a technical error")
    try expect(!SystemNotificationPolicy.shouldUseCompatibleFallback(for: .authorized), "keeps native delivery when authorized")

    let script = AppleScriptNotificationCommand.source(
        title: "Example \"Channel\"",
        subtitle: "Live Now",
        body: "Example \\ path\nsecond line"
    )
    try expect(script == "display notification \"Example \\\\ path second line\" with title \"Example \\\"Channel\\\"\" subtitle \"Live Now\" sound name \"Glass\"", "escapes fallback content without breaking AppleScript")
}
