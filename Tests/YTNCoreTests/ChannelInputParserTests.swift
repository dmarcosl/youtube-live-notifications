import Foundation
import YTNCore

func channelInputParserTests() throws {
    let handle = try ChannelInputParser.parse("  @example-channel  ")
    try expect(handle.canonicalURL.absoluteString == "https://www.youtube.com/@example-channel/streams", "converts a handle to a streams URL")

    let channelID = try ChannelInputParser.parse("https://youtube.com/channel/UC123456789/featured")
    try expect(channelID.canonicalURL.absoluteString == "https://www.youtube.com/channel/UC123456789/streams", "normalizes a channel ID URL")

    try expectThrows("rejects video URLs") {
        _ = try ChannelInputParser.parse("https://www.youtube.com/watch?v=abc")
    }
}
