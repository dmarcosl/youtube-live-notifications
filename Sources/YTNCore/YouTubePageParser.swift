import Foundation

public enum YouTubePageParserError: LocalizedError, Equatable {
    case initialDataMissing
    case invalidInitialData
    case channelIdentityMissing

    public var errorDescription: String? {
        switch self {
        case .initialDataMissing: "YouTube did not return channel information."
        case .invalidInitialData: "YouTube returned a response that could not be read."
        case .channelIdentityMissing: "The channel could not be identified."
        }
    }
}

public enum YouTubePageParser {
    public static func parse(html: String) throws -> ParsedYouTubePage {
        let json = try extractInitialData(from: html)
        guard let root = try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any] else {
            throw YouTubePageParserError.invalidInitialData
        }

        guard let metadata = firstDictionary(named: "channelMetadataRenderer", in: root),
              let channelID = metadata["externalId"] as? String,
              !channelID.isEmpty,
              let channelName = metadata["title"] as? String,
              !channelName.isEmpty else {
            throw YouTubePageParserError.channelIdentityMissing
        }

        let handleURL = (metadata["vanityChannelUrl"] as? String).flatMap(URL.init(string:))
        var uniqueEvents: [String: LiveEvent] = [:]
        for renderer in videoRenderers(in: root) {
            guard let event = liveEvent(from: renderer) else { continue }
            if uniqueEvents[event.videoID]?.status != .live || event.status == .live {
                uniqueEvents[event.videoID] = event
            }
        }
        for lockup in dictionaries(named: "lockupViewModel", in: root) {
            guard let event = liveEvent(fromLockup: lockup) else { continue }
            if uniqueEvents[event.videoID]?.status != .live || event.status == .live {
                uniqueEvents[event.videoID] = event
            }
        }

        return ParsedYouTubePage(
            channelID: channelID,
            channelName: channelName,
            handleURL: handleURL,
            events: uniqueEvents.values.sorted { lhs, rhs in
                switch (lhs.status, rhs.status) {
                case (.live, .scheduled): true
                case (.scheduled, .live): false
                default: (lhs.scheduledStart ?? .distantFuture) < (rhs.scheduledStart ?? .distantFuture)
                }
            }
        )
    }

    private static func extractInitialData(from html: String) throws -> Substring {
        let markers = ["var ytInitialData =", "window[\"ytInitialData\"] =", "ytInitialData ="]
        guard let markerRange = markers.compactMap({ html.range(of: $0) }).min(by: { $0.lowerBound < $1.lowerBound }),
              let openingBrace = html[markerRange.upperBound...].firstIndex(of: "{") else {
            throw YouTubePageParserError.initialDataMissing
        }

        var depth = 0
        var inString = false
        var escaped = false
        var cursor = openingBrace
        while cursor < html.endIndex {
            let character = html[cursor]
            if inString {
                if escaped {
                    escaped = false
                } else if character == "\\" {
                    escaped = true
                } else if character == "\"" {
                    inString = false
                }
            } else {
                if character == "\"" {
                    inString = true
                } else if character == "{" {
                    depth += 1
                } else if character == "}" {
                    depth -= 1
                    if depth == 0 { return html[openingBrace...cursor] }
                }
            }
            cursor = html.index(after: cursor)
        }
        throw YouTubePageParserError.invalidInitialData
    }

    private static func firstDictionary(named key: String, in value: Any) -> [String: Any]? {
        if let dictionary = value as? [String: Any] {
            if let match = dictionary[key] as? [String: Any] { return match }
            for child in dictionary.values {
                if let match = firstDictionary(named: key, in: child) { return match }
            }
        } else if let array = value as? [Any] {
            for child in array {
                if let match = firstDictionary(named: key, in: child) { return match }
            }
        }
        return nil
    }

    private static func videoRenderers(in value: Any) -> [[String: Any]] {
        var result: [[String: Any]] = []
        if let dictionary = value as? [String: Any] {
            for (key, child) in dictionary {
                if (key == "videoRenderer" || key == "gridVideoRenderer"),
                   let renderer = child as? [String: Any] {
                    result.append(renderer)
                } else {
                    result.append(contentsOf: videoRenderers(in: child))
                }
            }
        } else if let array = value as? [Any] {
            for child in array { result.append(contentsOf: videoRenderers(in: child)) }
        }
        return result
    }

    private static func dictionaries(named name: String, in value: Any) -> [[String: Any]] {
        var result: [[String: Any]] = []
        if let dictionary = value as? [String: Any] {
            for (key, child) in dictionary {
                if key == name, let match = child as? [String: Any] {
                    result.append(match)
                } else {
                    result.append(contentsOf: dictionaries(named: name, in: child))
                }
            }
        } else if let array = value as? [Any] {
            for child in array { result.append(contentsOf: dictionaries(named: name, in: child)) }
        }
        return result
    }

    private static func liveEvent(from renderer: [String: Any]) -> LiveEvent? {
        guard let videoID = renderer["videoId"] as? String,
              let title = text(from: renderer["title"]),
              !title.isEmpty else { return nil }

        if let upcoming = renderer["upcomingEventData"] as? [String: Any] {
            let start = (upcoming["startTime"] as? String)
                .flatMap(TimeInterval.init)
                .map(Date.init(timeIntervalSince1970:))
            return LiveEvent(videoID: videoID, title: title, status: .scheduled, scheduledStart: start)
        }

        let indicators = [renderer["thumbnailOverlays"], renderer["badges"]]
        if indicators.contains(where: { containsLiveIndicator($0) }) {
            return LiveEvent(videoID: videoID, title: title, status: .live, scheduledStart: nil)
        }
        return nil
    }

    private static func liveEvent(fromLockup lockup: [String: Any]) -> LiveEvent? {
        guard let videoID = lockup["contentId"] as? String,
              let metadata = firstDictionary(named: "lockupMetadataViewModel", in: lockup),
              let titleContainer = metadata["title"] as? [String: Any],
              let title = titleContainer["content"] as? String,
              !title.isEmpty else { return nil }

        let indicators = lockup["contentImage"]
        if containsLiveIndicator(indicators) {
            return LiveEvent(videoID: videoID, title: title, status: .live, scheduledStart: nil)
        }
        if containsUpcomingIndicator(indicators) {
            return LiveEvent(
                videoID: videoID,
                title: title,
                status: .scheduled,
                scheduledStart: scheduledDate(in: metadata)
            )
        }
        return nil
    }

    private static func scheduledDate(in value: Any) -> Date? {
        for candidate in strings(in: value) {
            let normalized = candidate
                .replacingOccurrences(of: "\u{202f}", with: " ")
                .replacingOccurrences(of: "\u{00a0}", with: " ")
            guard let range = normalized.range(of: "Scheduled for ", options: [.caseInsensitive]) else { continue }
            let rawDate = String(normalized[range.upperBound...])
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = .current
            formatter.dateFormat = "M/d/yy, h:mm a"
            if let date = formatter.date(from: rawDate) { return date }
        }
        return nil
    }

    private static func strings(in value: Any) -> [String] {
        if let string = value as? String { return [string] }
        if let dictionary = value as? [String: Any] {
            return dictionary.values.flatMap(strings(in:))
        }
        if let array = value as? [Any] {
            return array.flatMap(strings(in:))
        }
        return []
    }

    private static func text(from value: Any?) -> String? {
        guard let dictionary = value as? [String: Any] else { return nil }
        if let simple = dictionary["simpleText"] as? String { return simple }
        if let runs = dictionary["runs"] as? [[String: Any]] {
            return runs.compactMap { $0["text"] as? String }.joined()
        }
        return nil
    }

    private static func containsLiveIndicator(_ value: Any?) -> Bool {
        if let text = value as? String {
            let normalized = text.uppercased()
            return normalized == "LIVE" || normalized == "BADGE_STYLE_TYPE_LIVE_NOW"
        }
        if let dictionary = value as? [String: Any] {
            return dictionary.values.contains(where: containsLiveIndicator)
        }
        if let array = value as? [Any] {
            return array.contains(where: containsLiveIndicator)
        }
        return false
    }

    private static func containsUpcomingIndicator(_ value: Any?) -> Bool {
        if let text = value as? String {
            return text.uppercased().contains("UPCOMING")
        }
        if let dictionary = value as? [String: Any] {
            return dictionary.values.contains(where: containsUpcomingIndicator)
        }
        if let array = value as? [Any] {
            return array.contains(where: containsUpcomingIndicator)
        }
        return false
    }
}
