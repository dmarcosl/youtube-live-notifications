import Foundation

public struct YTNState: Codable, Equatable, Sendable {
    public var channelList: ChannelList
    public var ledger: NotificationLedger
    public var pollIntervalMinutes: Int
    public var notificationHistory: NotificationHistory
    public var language: AppLanguage

    public init(
        channelList: ChannelList = ChannelList(),
        ledger: NotificationLedger = NotificationLedger(),
        pollIntervalMinutes: Int = 15,
        notificationHistory: NotificationHistory = NotificationHistory(),
        language: AppLanguage = AppLanguage.preferred(from: Locale.preferredLanguages)
    ) {
        self.channelList = channelList
        self.ledger = ledger
        self.pollIntervalMinutes = pollIntervalMinutes
        self.notificationHistory = notificationHistory
        self.language = language
    }

    private enum CodingKeys: String, CodingKey {
        case channelList
        case ledger
        case pollIntervalMinutes
        case notificationHistory
        case language
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        channelList = try container.decode(ChannelList.self, forKey: .channelList)
        ledger = try container.decode(NotificationLedger.self, forKey: .ledger)
        pollIntervalMinutes = try container.decode(Int.self, forKey: .pollIntervalMinutes)
        notificationHistory = try container.decodeIfPresent(NotificationHistory.self, forKey: .notificationHistory) ?? NotificationHistory()
        language = try container.decodeIfPresent(AppLanguage.self, forKey: .language)
            ?? (decoder.userInfo[.fallbackAppLanguage] as? AppLanguage)
            ?? .english
    }
}

public enum YTNStateCodec {
    public static func encode(_ state: YTNState) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(state)
    }

    public static func decode(
        _ data: Data?,
        preferredLanguages: [String] = Locale.preferredLanguages
    ) throws -> YTNState {
        let fallbackLanguage = AppLanguage.preferred(from: preferredLanguages)
        guard let data else { return YTNState(language: fallbackLanguage) }
        let decoder = JSONDecoder()
        decoder.userInfo[.fallbackAppLanguage] = fallbackLanguage
        return try decoder.decode(YTNState.self, from: data)
    }
}

private extension CodingUserInfoKey {
    static let fallbackAppLanguage = CodingUserInfoKey(rawValue: "YouTubeLiveNotifications.fallbackAppLanguage")!
}

public enum YouTubeRequestFactory {
    public static func make(url: URL) -> URLRequest {
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        var items = components.queryItems ?? []
        items.removeAll { $0.name == "hl" }
        items.append(URLQueryItem(name: "hl", value: "en"))
        components.queryItems = items

        var request = URLRequest(url: components.url!, timeoutInterval: 20)
        request.setValue(
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Version/18.0 Safari/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.setValue("CONSENT=YES+cb", forHTTPHeaderField: "Cookie")
        return request
    }
}
