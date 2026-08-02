import Foundation
import YTNCore

func notificationHistoryTests() throws {
    let channelA = MonitoredChannel(
        id: "channel-a",
        name: "Example Channel A",
        url: URL(string: "https://youtube.com/@example-channel-a/streams")!
    )
    let channelB = MonitoredChannel(
        id: "channel-b",
        name: "Example Channel B",
        url: URL(string: "https://youtube.com/@example-channel-b/streams")!
    )
    let firstSeen = Date(timeIntervalSince1970: 1_700_000_000)
    let later = firstSeen.addingTimeInterval(300)
    let scheduled = LiveEvent(
        videoID: "event-a",
        title: "Scheduled Stream",
        status: .scheduled,
        scheduledStart: later.addingTimeInterval(3_600)
    )
    let other = LiveEvent(
        videoID: "event-b",
        title: "Live Stream B",
        status: .live,
        scheduledStart: nil
    )

    var history = NotificationHistory()
    history.observe([scheduled], for: channelA, at: firstSeen)
    history.observe([LiveEvent(videoID: "event-a", title: "Updated Stream", status: .live, scheduledStart: scheduled.scheduledStart)], for: channelA, at: later)
    history.observe([other], for: channelB, at: later.addingTimeInterval(60))

    try expect(history.records.count == 2, "updates the same event without duplicating it")
    let updated = history.records.first(where: { $0.videoID == "event-a" })
    try expect(updated?.title == "Updated Stream", "keeps the latest event data")
    try expect(updated?.observedStatus == .live, "updates the event status")
    try expect(updated?.firstSeenAt == firstSeen, "preserves the first detection date")
    try expect(updated?.lastSeenAt == later, "updates the latest detection date")

    history.markNotified(videoID: "event-a", channelID: channelA.id, at: later)
    try expect(history.records.first(where: { $0.videoID == "event-a" })?.notifiedAt == later, "records when the notification was delivered")

    let snapshot = MonitorSnapshot(entries: [
        ChannelEventSnapshot(channel: channelA, events: [LiveEvent(videoID: "event-a", title: "Updated Stream", status: .live, scheduledStart: scheduled.scheduledStart)]),
        ChannelEventSnapshot(channel: channelB, events: []),
    ])

    let all = history.filtered(channelID: nil, state: .all, snapshot: snapshot, now: later)
    try expect(all.map(\.videoID) == ["event-b", "event-a"], "sorts events by descending date")
    try expect(history.filtered(channelID: channelA.id, state: .all, snapshot: snapshot, now: later).map(\.videoID) == ["event-a"], "filters by channel")
    try expect(history.filtered(channelID: nil, state: .live, snapshot: snapshot, now: later).map(\.videoID) == ["event-a"], "identifies events that are currently live")
    try expect(history.filtered(channelID: nil, state: .past, snapshot: snapshot, now: later).map(\.videoID) == ["event-b"], "identifies events no longer present on a checked channel")

    var futureHistory = NotificationHistory()
    futureHistory.observe([scheduled], for: channelA, at: firstSeen)
    let futureSnapshot = MonitorSnapshot(entries: [ChannelEventSnapshot(channel: channelA, events: [scheduled])])
    try expect(futureHistory.filtered(channelID: nil, state: .scheduled, snapshot: futureSnapshot, now: firstSeen).map(\.videoID) == ["event-a"], "identifies future events")
}
