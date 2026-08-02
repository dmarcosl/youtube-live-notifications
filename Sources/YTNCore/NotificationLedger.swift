import Foundation

public struct NotificationLedger: Codable, Equatable, Sendable {
    private var seenEventKeys: Set<String>

    public init(seenEventKeys: Set<String> = []) {
        self.seenEventKeys = seenEventKeys
    }

    public mutating func candidates(_ events: [LiveEvent], for channel: MonitoredChannel) -> [LiveEvent] {
        if channel.isMuted {
            for event in events { seenEventKeys.insert(key(for: event, channel: channel)) }
            return []
        }
        return events.filter { !seenEventKeys.contains(key(for: $0, channel: channel)) }
    }

    public mutating func markDelivered(_ event: LiveEvent, for channel: MonitoredChannel) {
        seenEventKeys.insert(key(for: event, channel: channel))
    }

    private func key(for event: LiveEvent, channel: MonitoredChannel) -> String {
        "v2:\(channel.id):\(event.videoID)"
    }
}
