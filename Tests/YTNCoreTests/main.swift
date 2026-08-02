import Foundation
import YTNCore

struct TestFailure: Error, CustomStringConvertible {
    let description: String
}

func expect(_ condition: @autoclosure () -> Bool, _ message: String) throws {
    guard condition() else { throw TestFailure(description: "FAIL: \(message)") }
}

func expectThrows(_ message: String, operation: () throws -> Void) throws {
    do {
        try operation()
        throw TestFailure(description: "FAIL: \(message)")
    } catch is TestFailure {
        throw TestFailure(description: "FAIL: \(message)")
    } catch {}
}

let suites: [(String, () throws -> Void)] = [
    ("ChannelInputParser", channelInputParserTests),
    ("YouTubePageParser", youtubePageParserTests),
    ("NotificationLedger", notificationLedgerTests),
    ("ChannelList", channelListTests),
    ("AppState", appStateTests),
    ("YouTubeRequestFactory", youtubeRequestFactoryTests),
    ("MonitorSnapshot", monitorSnapshotTests),
    ("NotificationHistory", notificationHistoryTests),
    ("Localization", localizationTests),
    ("SystemNotificationPolicy", systemNotificationPolicyTests),
]

do {
    for (name, suite) in suites {
        try suite()
        print("✓ \(name)")
    }
    print("\n\(suites.count) suites passed")
    if let fixturePath = CommandLine.arguments.dropFirst().first {
        let html = try String(contentsOfFile: fixturePath, encoding: .utf8)
        let page = try YouTubePageParser.parse(html: html)
        print("✓ Live response: \(page.channelName), \(page.events.count) active or scheduled event(s)")
    }
} catch {
    fputs("\(error)\n", stderr)
    exit(1)
}
