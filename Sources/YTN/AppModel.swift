import AppKit
import Combine
import Foundation
import YTNCore

@MainActor
final class AppModel: ObservableObject {
    private enum StatusState {
        case ready
        case channelAdded
        case addFirstChannel
        case channelRemoved
        case checking
        case allUpToDate
        case newNotices(Int)
        case partialCheck
        case activity
    }

    private enum ErrorState {
        case localized(LocalizationKey, [String: String] = [:])
        case raw(String)
    }

    @Published private(set) var state: YTNState
    @Published var channelInput = ""
    @Published private(set) var isAdding = false
    @Published private(set) var isChecking = false
    @Published private(set) var lastCheck: Date?
    @Published private var statusState: StatusState = .ready
    @Published private var errorState: ErrorState?
    @Published private(set) var notificationMode: NotificationMode = .checking
    @Published private(set) var snapshot = MonitorSnapshot()

    let intervalOptions = [5, 15, 30, 60, 120]

    private let repository: StateRepository
    private let client = YouTubeClient()
    private let notifier = SystemNotifier()
    private var schedulerTask: Task<Void, Never>?

    init(repository: StateRepository = StateRepository()) {
        self.repository = repository
        self.state = repository.load()
    }

    var channels: [MonitoredChannel] { state.channelList.channels }
    var notificationHistory: NotificationHistory { state.notificationHistory }
    var activeChannelCount: Int { channels.filter { !$0.isMuted }.count }
    var visibleEventCount: Int { snapshot.liveCount + snapshot.scheduledCount }
    var appVersion: String {
        AppIdentity.version(
            shortVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
            build: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        )
    }

    var language: AppLanguage {
        get { state.language }
        set {
            state.language = newValue
            persist()
        }
    }

    var statusMessage: String {
        switch statusState {
        case .ready: text(.ready)
        case .channelAdded: text(.channelAdded)
        case .addFirstChannel: text(.addFirstChannel)
        case .channelRemoved: text(.channelRemoved)
        case .checking: text(.checking)
        case .allUpToDate: text(.allUpToDate)
        case .newNotices(let count): text(.newNotices, ["count": "\(count)", "suffix": count == 1 ? "" : "s"])
        case .partialCheck: text(.partialCheck)
        case .activity: activitySummary
        }
    }

    var errorMessage: String? {
        guard let errorState else { return nil }
        return switch errorState {
        case .localized(let key, let values): text(key, values)
        case .raw(let message): message
        }
    }

    var activitySummary: String {
        let live = snapshot.liveCount
        let scheduled = snapshot.scheduledCount
        return eventSummary(live: live, scheduled: scheduled)
    }

    func text(_ key: LocalizationKey, _ values: [String: String] = [:]) -> String {
        L10n.text(key, language: language, values: values)
    }

    func formattedDate(_ date: Date) -> String {
        L10n.dateTime(date, language: language)
    }

    func eventSummary(live: Int, scheduled: Int) -> String {
        if live == 0, scheduled == 0 { return text(.noActiveStreams) }
        if live > 0, scheduled > 0 {
            return text(.liveAndScheduled, ["live": "\(live)", "scheduled": "\(scheduled)", "suffix": scheduled == 1 ? "" : "s"])
        }
        if live > 0 { return text(.liveOnly, ["count": "\(live)"]) }
        return text(.scheduledOnly, ["count": "\(scheduled)", "suffix": scheduled == 1 ? "" : "s"])
    }

    var pollIntervalMinutes: Int {
        get { state.pollIntervalMinutes }
        set {
            state.pollIntervalMinutes = newValue
            persist()
            restartScheduler(checkImmediately: false)
        }
    }

    func start() {
        guard schedulerTask == nil else { return }
        restartScheduler(checkImmediately: !channels.isEmpty)
    }

    func addChannel() {
        let input = channelInput
        guard !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorState = .localized(.writeChannel)
            return
        }

        isAdding = true
        errorState = nil
        Task {
            defer { isAdding = false }
            do {
                let channel = try await client.resolve(input: input)
                try state.channelList.add(channel)
                channelInput = ""
                statusState = .channelAdded
                persist()
                await checkNow()
            } catch {
                errorState = localizedError(error)
            }
        }
    }

    func toggleMute(_ channelID: String) {
        state.channelList.toggleMute(channelID)
        persist()
    }

    func remove(_ channelID: String) {
        state.channelList.remove(channelID)
        snapshot = MonitorSnapshot(entries: snapshot.entries.filter { $0.channel.id != channelID })
        persist()
        statusState = channels.isEmpty ? .addFirstChannel : .channelRemoved
    }

    func checkNow() async {
        guard !isChecking else { return }
        guard !channels.isEmpty else {
            statusState = .addFirstChannel
            return
        }

        isChecking = true
        errorState = nil
        statusState = .checking
        defer { isChecking = false }

        var failures: [String] = []
        var deliveryFailures: [String] = []
        var notificationCount = 0
        var entries: [ChannelEventSnapshot] = []
        for channel in channels {
            do {
                let events = try await client.events(for: channel)
                entries.append(ChannelEventSnapshot(channel: channel, events: events))
                state.notificationHistory.observe(events, for: channel, at: Date())
                let unseen = state.ledger.candidates(events, for: channel)
                for event in unseen {
                    switch await notifier.send(event: event, channel: channel, mode: notificationMode, language: language) {
                    case .delivered:
                        state.ledger.markDelivered(event, for: channel)
                        state.notificationHistory.markNotified(videoID: event.videoID, channelID: channel.id, at: Date())
                        notificationCount += 1
                    case .failed(let message):
                        deliveryFailures.append(message)
                    }
                }
            } catch {
                failures.append(channel.name)
            }
        }

        lastCheck = Date()
        snapshot = MonitorSnapshot(entries: entries)
        persist()
        if !deliveryFailures.isEmpty {
            statusState = .activity
            errorState = deliveryFailures.first.map(ErrorState.raw)
        } else if failures.isEmpty {
            statusState = notificationCount == 0 ? .allUpToDate : .newNotices(notificationCount)
        } else {
            statusState = .partialCheck
            errorState = .localized(.queryFailed, ["channels": failures.joined(separator: ", ")])
        }
    }

    func openChannel(_ channel: MonitoredChannel) {
        NSWorkspace.shared.open(channel.url)
    }

    func openEvent(_ event: LiveEvent) {
        NSWorkspace.shared.open(event.watchURL)
    }

    func openNotification(_ record: NotificationRecord) {
        NSWorkspace.shared.open(record.eventURL)
    }

    func notificationRecords(channelID: String?, filter: EventTimeFilter) -> [NotificationRecord] {
        state.notificationHistory.filtered(
            channelID: channelID,
            state: filter,
            snapshot: snapshot,
            now: Date()
        )
    }

    func temporalState(for record: NotificationRecord) -> EventTemporalState {
        state.notificationHistory.temporalState(of: record, snapshot: snapshot, now: Date())
    }

    func openNotificationSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") else { return }
        NSWorkspace.shared.open(url)
    }

    private func restartScheduler(checkImmediately: Bool) {
        schedulerTask?.cancel()
        schedulerTask = Task { [weak self] in
            guard let self else { return }
            self.notificationMode = await self.notifier.prepare()
            if checkImmediately { await self.checkNow() }
            while !Task.isCancelled {
                let seconds = self.state.pollIntervalMinutes * 60
                do {
                    try await Task.sleep(for: .seconds(seconds))
                } catch {
                    return
                }
                await self.checkNow()
            }
        }
    }

    private func persist() {
        repository.save(state)
    }

    private func localizedError(_ error: Error) -> ErrorState {
        switch error {
        case ChannelInputError.empty: .localized(.channelInputEmpty)
        case ChannelInputError.unsupported: .localized(.channelInputUnsupported)
        case ChannelListError.duplicate: .localized(.duplicateChannel)
        case YouTubePageParserError.initialDataMissing: .localized(.initialDataMissing)
        case YouTubePageParserError.invalidInitialData: .localized(.invalidInitialData)
        case YouTubePageParserError.channelIdentityMissing: .localized(.channelIdentityMissing)
        case YouTubeClientError.invalidResponse: .localized(.youtubeInvalidResponse)
        case YouTubeClientError.httpStatus(let status): .localized(.youtubeHTTPStatus, ["code": "\(status)"])
        case YouTubeClientError.invalidText: .localized(.youtubeInvalidText)
        default: .raw(error.localizedDescription)
        }
    }
}
