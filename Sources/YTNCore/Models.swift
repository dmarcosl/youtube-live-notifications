import Foundation

public enum LiveStatus: String, Codable, Equatable, Sendable {
    case scheduled
    case live
}

public struct LiveEvent: Codable, Equatable, Sendable, Identifiable {
    public let videoID: String
    public let title: String
    public let status: LiveStatus
    public let scheduledStart: Date?

    public var id: String { videoID }
    public var watchURL: URL { URL(string: "https://www.youtube.com/watch?v=\(videoID)")! }

    public init(videoID: String, title: String, status: LiveStatus, scheduledStart: Date?) {
        self.videoID = videoID
        self.title = title
        self.status = status
        self.scheduledStart = scheduledStart
    }
}

public struct MonitoredChannel: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let url: URL
    public var isMuted: Bool

    public init(id: String, name: String, url: URL, isMuted: Bool = false) {
        self.id = id
        self.name = name
        self.url = url
        self.isMuted = isMuted
    }
}

public struct ParsedYouTubePage: Equatable, Sendable {
    public let channelID: String
    public let channelName: String
    public let handleURL: URL?
    public let events: [LiveEvent]
}
