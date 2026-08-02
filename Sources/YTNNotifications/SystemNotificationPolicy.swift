import UserNotifications

public enum SystemNotificationPolicy {
    public static let foregroundOptions: UNNotificationPresentationOptions = [.banner, .sound, .list]
    public static func shouldUseCompatibleFallback(for status: UNAuthorizationStatus) -> Bool {
        status == .denied
    }
}

public enum AppleScriptNotificationCommand {
    public static func source(title: String, subtitle: String, body: String) -> String {
        "display notification \"\(escaped(body))\" with title \"\(escaped(title))\" subtitle \"\(escaped(subtitle))\" sound name \"Glass\""
    }

    private static func escaped(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
    }
}
