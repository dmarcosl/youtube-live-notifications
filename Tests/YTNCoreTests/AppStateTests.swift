import Foundation
import YTNCore

func appStateTests() throws {
    let channel = MonitoredChannel(id: "channel-1", name: "Example Channel", url: URL(string: "https://youtube.com/@example-channel/streams")!)
    var list = ChannelList()
    try list.add(channel)
    var ledger = NotificationLedger()
    ledger.markDelivered(LiveEvent(videoID: "video-1", title: "Example Event", status: .live, scheduledStart: nil), for: channel)
    let state = YTNState(channelList: list, ledger: ledger, pollIntervalMinutes: 30)

    let restored = try YTNStateCodec.decode(YTNStateCodec.encode(state))
    try expect(restored == state, "persists channels, settings, and delivered events")
    let initial = try YTNStateCodec.decode(nil, preferredLanguages: ["ja-JP"])
    try expect(initial == YTNState(language: .japanese), "creates initial state using the macOS language")

    let legacyJSON = #"{"channelList":{"channels":[]},"ledger":{"seenEventKeys":[]},"pollIntervalMinutes":30}"#.data(using: .utf8)!
    let migrated = try YTNStateCodec.decode(legacyJSON, preferredLanguages: ["fr-FR"])
    try expect(migrated.notificationHistory.records.isEmpty, "migrates legacy state with an empty history")
    try expect(migrated.pollIntervalMinutes == 30, "preserves settings while migrating state")
    try expect(migrated.language == .english, "falls back to English while migrating legacy state")

    var englishState = state
    englishState.language = .english
    let restoredEnglish = try YTNStateCodec.decode(YTNStateCodec.encode(englishState), preferredLanguages: ["ja-JP"])
    try expect(restoredEnglish.language == .english, "persists the selected language")
}

func youtubeRequestFactoryTests() throws {
    let source = URL(string: "https://www.youtube.com/@example-channel/streams?foo=bar")!
    let request = YouTubeRequestFactory.make(url: source)

    try expect(request.url?.absoluteString.contains("hl=en") == true, "requests stable English YouTube output")
    try expect(request.url?.absoluteString.contains("foo=bar") == true, "preserves existing query parameters")
    try expect(request.value(forHTTPHeaderField: "User-Agent")?.contains("Mozilla") == true, "sends a browser user agent")
    try expect(request.timeoutInterval == 20, "limits the network timeout")
}
