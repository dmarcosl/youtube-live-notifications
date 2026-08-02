import Foundation
import YTNCore

func channelListTests() throws {
    let channel = MonitoredChannel(id: "channel-1", name: "Example Channel", url: URL(string: "https://youtube.com/@example-channel/streams")!)
    var list = ChannelList()
    try list.add(channel)
    try expectThrows("rejects a duplicate channel") {
        try list.add(channel)
    }

    list.toggleMute(channel.id)
    try expect(list.channels.first?.isMuted == true, "mutes a channel")
    list.remove(channel.id)
    try expect(list.channels.isEmpty, "removes a channel")
}
