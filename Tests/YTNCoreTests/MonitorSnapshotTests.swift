import Foundation
import YTNCore

func monitorSnapshotTests() throws {
    let first = MonitoredChannel(id: "channel-1", name: "Example Channel One", url: URL(string: "https://youtube.com/@example-channel-one/streams")!)
    let second = MonitoredChannel(id: "channel-2", name: "Example Channel Two", url: URL(string: "https://youtube.com/@example-channel-two/streams")!)
    let live = LiveEvent(videoID: "live", title: "Live Now", status: .live, scheduledStart: nil)
    let scheduled = LiveEvent(videoID: "scheduled", title: "Upcoming Stream", status: .scheduled, scheduledStart: nil)
    let snapshot = MonitorSnapshot(entries: [
        ChannelEventSnapshot(channel: first, events: [live, scheduled]),
        ChannelEventSnapshot(channel: second, events: []),
    ])

    try expect(snapshot.liveCount == 1, "counts active live streams")
    try expect(snapshot.scheduledCount == 1, "counts scheduled live streams")
    try expect(snapshot.events(for: first.id) == [live, scheduled], "exposes events for each channel")
    try expect(snapshot.events(for: second.id).isEmpty, "represents channels without events")
}
