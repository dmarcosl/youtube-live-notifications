import Foundation
import YTNCore

private let sampleHTML = #"""
<html><script>
var ytInitialData = {
  "metadata": {"channelMetadataRenderer": {
    "title": "Example Channel",
    "externalId": "UC_EXAMPLE",
    "vanityChannelUrl": "https://www.youtube.com/@example-channel"
  }},
  "contents": [{
    "videoRenderer": {
      "videoId": "live-1",
      "title": {"runs": [{"text": "Live stream with {braces}"}]},
      "thumbnailOverlays": [{"thumbnailOverlayTimeStatusRenderer": {
        "style": "LIVE", "text": {"simpleText": "LIVE"}
      }}]
    }
  }, {
    "gridVideoRenderer": {
      "videoId": "scheduled-1",
      "title": {"simpleText": "Upcoming live stream"},
      "upcomingEventData": {"startTime": "1893456000"}
    }
  }, {
    "videoRenderer": {
      "videoId": "ordinary-1",
      "title": {"simpleText": "Regular video"}
    }
  }]
};
</script></html>
"""#

func youtubePageParserTests() throws {
    let page = try YouTubePageParser.parse(html: sampleHTML)
    try expect(page.channelID == "UC_EXAMPLE", "extracts the channel ID")
    try expect(page.channelName == "Example Channel", "extracts the channel name")
    try expect(page.handleURL?.absoluteString == "https://www.youtube.com/@example-channel", "extracts the public URL")

    let events = page.events
    try expect(events.count == 2, "ignores videos that are not live streams")
    try expect(events.first(where: { $0.videoID == "live-1" })?.status == .live, "detects an active live stream")
    try expect(events.first(where: { $0.videoID == "scheduled-1" })?.status == .scheduled, "detects a scheduled live stream")
    try expect(events.first(where: { $0.videoID == "scheduled-1" })?.scheduledStart == Date(timeIntervalSince1970: 1_893_456_000), "extracts the scheduled date")

    let modernHTML = #"""
    <script>var ytInitialData = {
      "metadata":{"channelMetadataRenderer":{"title":"Modern Example Channel","externalId":"UC_MODERN_EXAMPLE"}},
      "contents":[
        {"lockupViewModel":{
          "contentId":"modern-live",
          "contentImage":{"thumbnailViewModel":{"overlays":[{"thumbnailBottomOverlayViewModel":{"badges":[{"thumbnailBadgeViewModel":{"text":"LIVE","badgeStyle":"THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE"}}]}}]}},
          "metadata":{"lockupMetadataViewModel":{"title":{"content":"Modern live stream"}}}
        }},
        {"lockupViewModel":{
          "contentId":"modern-upcoming",
          "contentImage":{"thumbnailViewModel":{"overlays":[{"thumbnailBottomOverlayViewModel":{"badges":[{"thumbnailBadgeViewModel":{"text":"Upcoming","badgeStyle":"THUMBNAIL_OVERLAY_BADGE_STYLE_DEFAULT"}}]}}]}},
          "metadata":{"lockupMetadataViewModel":{"title":{"content":"Modern scheduled stream"},"metadata":{"content":"Scheduled for 8/4/26, 11:45 AM"}}}
        }}
      ]
    };</script>
    """#
    let modernEvents = try YouTubePageParser.parse(html: modernHTML).events
    try expect(modernEvents.first(where: { $0.videoID == "modern-live" })?.status == .live, "detects the modern live stream format")
    try expect(modernEvents.first(where: { $0.videoID == "modern-upcoming" })?.status == .scheduled, "detects the modern upcoming stream format")
    try expect(modernEvents.first(where: { $0.videoID == "modern-upcoming" })?.scheduledStart != nil, "extracts the date from the modern upcoming format")
    try expect(modernEvents.first(where: { $0.videoID == "modern-live" })?.title == "Modern live stream", "extracts the modern format title")
}
