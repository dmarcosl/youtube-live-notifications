import Foundation

public struct ChannelReference: Equatable, Sendable {
    public let canonicalURL: URL
}

public enum ChannelInputError: LocalizedError, Equatable {
    case empty
    case unsupported

    public var errorDescription: String? {
        switch self {
        case .empty: "Enter a channel or paste its link."
        case .unsupported: "Use a YouTube channel link or an @handle."
        }
    }
}

public enum ChannelInputParser {
    public static func parse(_ input: String) throws -> ChannelReference {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { throw ChannelInputError.empty }

        if value.hasPrefix("@") {
            return try handleReference(String(value.dropFirst()))
        }

        if !value.contains("://"), !value.contains("/") {
            return try handleReference(value)
        }

        let urlString = value.contains("://") ? value : "https://\(value)"
        guard let inputURL = URL(string: urlString),
              let host = inputURL.host?.lowercased(),
              host == "youtube.com" || host == "www.youtube.com" || host == "m.youtube.com" else {
            throw ChannelInputError.unsupported
        }

        let components = inputURL.pathComponents.filter { $0 != "/" }
        guard let first = components.first else { throw ChannelInputError.unsupported }

        let canonicalPath: String
        if first.hasPrefix("@"), first.count > 1 {
            canonicalPath = "/\(first)/streams"
        } else if first == "channel", components.count >= 2, !components[1].isEmpty {
            canonicalPath = "/channel/\(components[1])/streams"
        } else {
            throw ChannelInputError.unsupported
        }

        return ChannelReference(canonicalURL: youtubeURL(path: canonicalPath))
    }

    private static func handleReference(_ handle: String) throws -> ChannelReference {
        let clean = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, !clean.contains("/") else { throw ChannelInputError.unsupported }
        return ChannelReference(canonicalURL: youtubeURL(path: "/@\(clean)/streams"))
    }

    private static func youtubeURL(path: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.youtube.com"
        components.path = path
        return components.url!
    }
}
