import Foundation

public enum EventTimeFilter: String, Codable, CaseIterable, Sendable {
    case all
    case scheduled
    case past
    case live
}

public enum EventTemporalState: String, Codable, Equatable, Sendable {
    case scheduled
    case past
    case live
}

public struct NotificationRecord: Codable, Equatable, Identifiable, Sendable {
    public let channelID: String
    public var channelName: String
    public let videoID: String
    public var title: String
    public var observedStatus: LiveStatus
    public var scheduledStart: Date?
    public let firstSeenAt: Date
    public var lastSeenAt: Date
    public var notifiedAt: Date?

    public var id: String { "\(channelID):\(videoID)" }
    public var eventURL: URL { URL(string: "https://www.youtube.com/watch?v=\(videoID)")! }
    public var displayDate: Date { notifiedAt ?? firstSeenAt }
}

public struct NotificationHistory: Codable, Equatable, Sendable {
    public private(set) var records: [NotificationRecord]

    public init(records: [NotificationRecord] = []) {
        self.records = records
    }

    public mutating func observe(_ events: [LiveEvent], for channel: MonitoredChannel, at date: Date) {
        for event in events {
            if let index = records.firstIndex(where: { $0.channelID == channel.id && $0.videoID == event.videoID }) {
                records[index].channelName = channel.name
                records[index].title = event.title
                records[index].observedStatus = event.status
                records[index].scheduledStart = event.scheduledStart ?? records[index].scheduledStart
                records[index].lastSeenAt = date
            } else {
                records.append(NotificationRecord(
                    channelID: channel.id,
                    channelName: channel.name,
                    videoID: event.videoID,
                    title: event.title,
                    observedStatus: event.status,
                    scheduledStart: event.scheduledStart,
                    firstSeenAt: date,
                    lastSeenAt: date,
                    notifiedAt: nil
                ))
            }
        }

        if records.count > 500 {
            records = Array(records.sorted { $0.displayDate > $1.displayDate }.prefix(500))
        }
    }

    public mutating func markNotified(videoID: String, channelID: String, at date: Date) {
        guard let index = records.firstIndex(where: { $0.channelID == channelID && $0.videoID == videoID }) else { return }
        records[index].notifiedAt = date
    }

    public func temporalState(
        of record: NotificationRecord,
        snapshot: MonitorSnapshot,
        now: Date
    ) -> EventTemporalState {
        if let entry = snapshot.entries.first(where: { $0.channel.id == record.channelID }) {
            if let event = entry.events.first(where: { $0.videoID == record.videoID }) {
                return event.status == .live ? .live : .scheduled
            }
            return .past
        }

        if record.observedStatus == .live { return .live }
        if let scheduledStart = record.scheduledStart, scheduledStart <= now { return .past }
        return .scheduled
    }

    public func filtered(
        channelID: String?,
        state: EventTimeFilter,
        snapshot: MonitorSnapshot,
        now: Date
    ) -> [NotificationRecord] {
        records
            .filter { channelID == nil || $0.channelID == channelID }
            .filter { record in
                switch state {
                case .all: true
                case .scheduled: temporalState(of: record, snapshot: snapshot, now: now) == .scheduled
                case .past: temporalState(of: record, snapshot: snapshot, now: now) == .past
                case .live: temporalState(of: record, snapshot: snapshot, now: now) == .live
                }
            }
            .sorted { lhs, rhs in
                if lhs.displayDate == rhs.displayDate { return lhs.id < rhs.id }
                return lhs.displayDate > rhs.displayDate
            }
    }
}
