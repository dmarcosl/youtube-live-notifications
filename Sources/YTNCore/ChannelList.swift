import Foundation

public enum ChannelListError: LocalizedError, Equatable {
    case duplicate

    public var errorDescription: String? { "This channel is already in your list." }
}

public struct ChannelList: Codable, Equatable, Sendable {
    public private(set) var channels: [MonitoredChannel]

    public init(channels: [MonitoredChannel] = []) {
        self.channels = channels
    }

    public mutating func add(_ channel: MonitoredChannel) throws {
        guard !channels.contains(where: { $0.id == channel.id }) else {
            throw ChannelListError.duplicate
        }
        channels.append(channel)
        channels.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    public mutating func toggleMute(_ channelID: String) {
        guard let index = channels.firstIndex(where: { $0.id == channelID }) else { return }
        channels[index].isMuted.toggle()
    }

    public mutating func remove(_ channelID: String) {
        channels.removeAll { $0.id == channelID }
    }
}
