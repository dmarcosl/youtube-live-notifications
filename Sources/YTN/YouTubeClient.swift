import Foundation
import YTNCore

enum YouTubeClientError: LocalizedError {
    case invalidResponse
    case httpStatus(Int)
    case invalidText

    var errorDescription: String? {
        switch self {
        case .invalidResponse: "YouTube did not respond correctly."
        case .httpStatus(let status): "YouTube responded with status code \(status)."
        case .invalidText: "The YouTube response was not valid text."
        }
    }
}

struct YouTubeClient: Sendable {
    func resolve(input: String) async throws -> MonitoredChannel {
        let reference = try ChannelInputParser.parse(input)
        let page = try await load(url: reference.canonicalURL)
        let stableURL = URL(string: "https://www.youtube.com/channel/\(page.channelID)/streams")!
        return MonitoredChannel(id: page.channelID, name: page.channelName, url: stableURL)
    }

    func events(for channel: MonitoredChannel) async throws -> [LiveEvent] {
        try await load(url: channel.url).events
    }

    private func load(url: URL) async throws -> ParsedYouTubePage {
        let (data, response) = try await URLSession.shared.data(for: YouTubeRequestFactory.make(url: url))
        guard let response = response as? HTTPURLResponse else { throw YouTubeClientError.invalidResponse }
        guard (200..<300).contains(response.statusCode) else { throw YouTubeClientError.httpStatus(response.statusCode) }
        guard let html = String(data: data, encoding: .utf8) else { throw YouTubeClientError.invalidText }
        return try YouTubePageParser.parse(html: html)
    }
}
