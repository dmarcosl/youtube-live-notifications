import Foundation

public struct ChannelEventSnapshot: Equatable, Sendable, Identifiable {
    public let channel: MonitoredChannel
    public let events: [LiveEvent]
    public var id: String { channel.id }

    public init(channel: MonitoredChannel, events: [LiveEvent]) {
        self.channel = channel
        self.events = events
    }
}

public struct MonitorSnapshot: Equatable, Sendable {
    public let entries: [ChannelEventSnapshot]

    public init(entries: [ChannelEventSnapshot] = []) {
        self.entries = entries
    }

    public var liveCount: Int {
        entries.reduce(0) { count, entry in count + entry.events.count(where: { $0.status == .live }) }
    }

    public var scheduledCount: Int {
        entries.reduce(0) { count, entry in count + entry.events.count(where: { $0.status == .scheduled }) }
    }

    public func events(for channelID: String) -> [LiveEvent] {
        entries.first(where: { $0.channel.id == channelID })?.events ?? []
    }
}
