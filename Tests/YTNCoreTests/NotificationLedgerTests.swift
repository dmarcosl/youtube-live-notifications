import Foundation
import YTNCore

private let sampleEvent = LiveEvent(videoID: "video-1", title: "Example Live Stream", status: .scheduled, scheduledStart: nil)

func notificationLedgerTests() throws {
    let channel = MonitoredChannel(id: "channel-1", name: "Example Channel", url: URL(string: "https://youtube.com/@example-channel/streams")!)

    var ledger = NotificationLedger()
    try expect(ledger.candidates([sampleEvent], for: channel) == [sampleEvent], "returns a pending event")
    try expect(ledger.candidates([sampleEvent], for: channel) == [sampleEvent], "keeps an event pending after an undelivered attempt")
    ledger.markDelivered(sampleEvent, for: channel)
    try expect(ledger.candidates([sampleEvent], for: channel).isEmpty, "consumes an event after confirmed delivery")

    var mutedLedger = NotificationLedger()
    var muted = MonitoredChannel(id: "channel-1", name: "Example Channel", url: channel.url, isMuted: true)
    try expect(mutedLedger.candidates([sampleEvent], for: muted).isEmpty, "does not create candidates for a muted channel")
    muted.isMuted = false
    try expect(mutedLedger.candidates([sampleEvent], for: muted).isEmpty, "keeps events observed while muted as seen")

    var perChannelLedger = NotificationLedger()
    let other = MonitoredChannel(id: "channel-2", name: "Other Example Channel", url: URL(string: "https://youtube.com/@example-channel-two/streams")!)
    perChannelLedger.markDelivered(sampleEvent, for: channel)
    try expect(perChannelLedger.candidates([sampleEvent], for: other) == [sampleEvent], "allows the same video to notify for another channel")

    let legacyKey = "\(channel.id):\(sampleEvent.videoID)"
    var migratedLedger = NotificationLedger(seenEventKeys: [legacyKey])
    try expect(migratedLedger.candidates([sampleEvent], for: channel) == [sampleEvent], "retries events consumed by the previous ledger bug")
}
