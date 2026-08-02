import Foundation
import UserNotifications
import YTNCore
import YTNNotifications

enum NotificationMode: Equatable, Sendable {
    case checking
    case native
    case compatible
    case denied

    func title(language: AppLanguage) -> String {
        switch self {
        case .checking: L10n.text(.permissionsChecking, language: language)
        case .native: L10n.text(.notificationsActive, language: language)
        case .compatible: L10n.text(.notificationsCompatible, language: language)
        case .denied: L10n.text(.notificationsDisabled, language: language)
        }
    }

    func detail(language: AppLanguage) -> String? {
        switch self {
        case .compatible: L10n.text(.compatibleDetail, language: language)
        case .denied: L10n.text(.deniedDetail, language: language)
        default: nil
        }
    }

    var systemImage: String {
        switch self {
        case .checking: "hourglass"
        case .native: "bell.badge.fill"
        case .compatible: "bell.and.waves.left.and.right.fill"
        case .denied: "bell.slash.fill"
        }
    }
}

enum NotificationDeliveryResult: Sendable {
    case delivered
    case failed(String)
}

@MainActor
final class SystemNotifier {
    private let center = UNUserNotificationCenter.current()

    func prepare() async -> NotificationMode {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return .native
        case .denied:
            return SystemNotificationPolicy.shouldUseCompatibleFallback(for: settings.authorizationStatus) ? .compatible : .denied
        case .notDetermined:
            do {
                return try await center.requestAuthorization(options: [.alert, .sound]) ? .native : .denied
            } catch {
                return .compatible
            }
        @unknown default:
            return .compatible
        }
    }

    func send(
        event: LiveEvent,
        channel: MonitoredChannel,
        mode: NotificationMode,
        language: AppLanguage
    ) async -> NotificationDeliveryResult {
        switch mode {
        case .native:
            return await sendNative(event: event, channel: channel, language: language)
        case .compatible:
            return await sendCompatible(event: event, channel: channel, language: language)
        case .denied:
            return .failed(L10n.text(.notificationDisabledError, language: language))
        case .checking:
            return .failed(L10n.text(.notificationCheckingError, language: language))
        }
    }

    private func sendNative(event: LiveEvent, channel: MonitoredChannel, language: AppLanguage) async -> NotificationDeliveryResult {
        let content = UNMutableNotificationContent()
        content.title = notificationTitle(event: event, channel: channel, language: language)
        content.subtitle = L10n.text(event.status == .live ? .liveNowSubtitle : .upcomingStream, language: language)
        content.body = body(for: event, language: language)
        content.sound = .default
        content.userInfo = ["url": event.watchURL.absoluteString]

        let request = UNNotificationRequest(
            identifier: "\(channel.id)-\(event.videoID)",
            content: content,
            trigger: nil
        )
        do {
            try await center.add(request)
            return .delivered
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    private func sendCompatible(event: LiveEvent, channel: MonitoredChannel, language: AppLanguage) async -> NotificationDeliveryResult {
        let title = notificationTitle(event: event, channel: channel, language: language)
        let subtitle = L10n.text(event.status == .live ? .liveNowSubtitle : .upcomingStream, language: language)
        let script = AppleScriptNotificationCommand.source(title: title, subtitle: subtitle, body: body(for: event, language: language))
        let compatibleError = L10n.text(.compatibleServiceError, language: language, values: ["code": "__CODE__"])

        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
                process.arguments = ["-e", script]
                do {
                    try process.run()
                    process.waitUntilExit()
                    if process.terminationStatus == 0 {
                        continuation.resume(returning: .delivered)
                    } else {
                        continuation.resume(returning: .failed(compatibleError.replacingOccurrences(of: "__CODE__", with: "\(process.terminationStatus)")))
                    }
                } catch {
                    continuation.resume(returning: .failed(error.localizedDescription))
                }
            }
        }
    }

    private func notificationTitle(event: LiveEvent, channel: MonitoredChannel, language: AppLanguage) -> String {
        L10n.text(
            event.status == .live ? .channelIsLive : .scheduledOnChannel,
            language: language,
            values: ["channel": channel.name]
        )
    }

    private func body(for event: LiveEvent, language: AppLanguage) -> String {
        if event.status == .scheduled, let start = event.scheduledStart {
            return "\(event.title) · \(L10n.dateTime(start, language: language))"
        }
        return event.title
    }
}
