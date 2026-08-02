import AppKit
import SwiftUI
import YTNCore

struct MenuContentView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(model.text(.openYTN), systemImage: "rectangle.on.rectangle") {
            openWindow(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }
        .keyboardShortcut("o")

        Button(model.text(.checkNow), systemImage: "arrow.clockwise") {
            Task { await model.checkNow() }
        }
        .disabled(model.channels.isEmpty || model.isChecking)

        Divider()
        Text(channelIntervalSummary)
        Text(model.activitySummary)
        Text(model.statusMessage)
        Divider()

        Button(model.text(.quitYTN), systemImage: "power") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private var channelIntervalSummary: String {
        model.text(
            model.channels.count == 1 ? .channelsIntervalSingular : .channelsIntervalPlural,
            ["count": "\(model.channels.count)", "minutes": "\(model.pollIntervalMinutes)"]
        )
    }
}

private enum AppSection: String, CaseIterable, Identifiable {
    case home
    case notifications
    case about

    var id: Self { self }
    var systemImage: String {
        switch self {
        case .home: "rectangle.grid.1x2"
        case .notifications: "bell.badge"
        case .about: "info.circle"
        }
    }

    func title(language: AppLanguage) -> String {
        let key: LocalizationKey = switch self {
        case .home: .home
        case .notifications: .notifications
        case .about: .about
        }
        return L10n.text(key, language: language)
    }
}

struct MainView: View {
    @EnvironmentObject private var model: AppModel
    @State private var selection: AppSection? = .home

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                brand
                List(AppSection.allCases, selection: $selection) { section in
                    Label(section.title(language: model.language), systemImage: section.systemImage)
                        .badge(section == .notifications ? model.notificationHistory.records.count : 0)
                        .tag(section)
                }
                .listStyle(.sidebar)
                languagePicker
            }
            .navigationSplitViewColumnWidth(min: 210, ideal: 230, max: 280)
        } detail: {
            switch selection ?? .home {
            case .home: HomeView()
            case .notifications: NotificationsView()
            case .about: AboutView()
            }
        }
        .frame(minWidth: 780, minHeight: 550)
        .background(Color(nsColor: .windowBackgroundColor))
        .task { model.start() }
    }

    private var brand: some View {
        HStack(spacing: 10) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.red)
                .frame(width: 32, height: 32)
                .background(.red.opacity(0.11), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 1) {
                Text(AppIdentity.name).font(.headline).lineLimit(2)
                Text(model.text(.youtubeLive)).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.top, 14)
        .padding(.bottom, 10)
    }

    private var languagePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Divider()
            Label(model.text(.language), systemImage: "globe")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Picker(model.text(.language), selection: Binding(
                get: { model.language },
                set: { model.language = $0 }
            )) {
                Text(model.text(.languageSpanish)).tag(AppLanguage.spanish)
                Text(model.text(.languageEnglish)).tag(AppLanguage.english)
                Text(model.text(.languageJapanese)).tag(AppLanguage.japanese)
            }
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }
}

private struct AboutView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                hero
                Text(model.text(.aboutDescription))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 590)
                featureGrid
                details
                Link(destination: AppIdentity.repositoryURL) {
                    Label(model.text(.viewOnGitHub), systemImage: "arrow.up.right.square")
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(model.text(.viewOnGitHub))
                VStack(spacing: 8) {
                    Text(model.text(.aboutDisclaimer))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                    Text(model.text(.copyright))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: 570)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 28)
            .padding(.vertical, 34)
        }
        .navigationTitle(model.text(.about))
    }

    private var hero: some View {
        VStack(spacing: 10) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(.red)
                .frame(width: 68, height: 68)
                .background(.red.opacity(0.11), in: RoundedRectangle(cornerRadius: 17))
            Text(AppIdentity.name)
                .font(.title.weight(.semibold))
                .multilineTextAlignment(.center)
            Text(model.text(.aboutTagline))
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("\(model.text(.version)) \(model.appVersion)")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }

    private var featureGrid: some View {
        HStack(alignment: .top, spacing: 12) {
            AboutFeature(
                icon: "bell.badge.fill",
                color: .red,
                title: model.text(.aboutAlertsTitle),
                description: model.text(.aboutAlertsDescription)
            )
            AboutFeature(
                icon: "lock.fill",
                color: .blue,
                title: model.text(.aboutLocalTitle),
                description: model.text(.aboutLocalDescription)
            )
            AboutFeature(
                icon: "macwindow",
                color: .purple,
                title: model.text(.aboutNativeTitle),
                description: model.text(.aboutNativeDescription)
            )
        }
        .frame(maxWidth: 650)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(model.text(.aboutDetails))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Grid(alignment: .leading, horizontalSpacing: 28, verticalSpacing: 12) {
                detailRow(model.text(.platform), model.text(.platformValue), icon: "laptopcomputer")
                Divider().gridCellColumns(2)
                detailRow(model.text(.storage), model.text(.storageValue), icon: "internaldrive")
                Divider().gridCellColumns(2)
                detailRow(model.text(.apiAccess), model.text(.apiAccessValue), icon: "key.slash")
            }
            .padding(16)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            }
        }
        .frame(maxWidth: 650)
    }

    private func detailRow(_ label: String, _ value: String, icon: String) -> some View {
        GridRow {
            Label(label, systemImage: icon).foregroundStyle(.secondary)
            Text(value).frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

private struct AboutFeature: View {
    let icon: String
    let color: Color
    let title: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 34, height: 34)
                .background(color.opacity(0.11), in: RoundedRectangle(cornerRadius: 9))
            Text(title).font(.subheadline.weight(.semibold))
            Text(description).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading)
        .padding(14)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct HomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            pageHeader
            Divider()
            controls
            channelSection
        }
        .navigationTitle(model.text(.home))
    }

    private var pageHeader: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(model.text(.yourChannels)).font(.title2.weight(.semibold))
                Text(model.text(.homeDescription)).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Label(model.activitySummary, systemImage: model.snapshot.liveCount > 0 ? "dot.radiowaves.left.and.right" : "calendar.badge.clock")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(model.snapshot.liveCount > 0 ? Color.red : Color.primary)
                Text(checkDescription).font(.caption).foregroundStyle(.secondary)
            }
            Button { Task { await model.checkNow() } } label: { Image(systemName: "arrow.clockwise") }
                .help(model.text(.checkNow))
                .disabled(model.channels.isEmpty || model.isChecking)
        }
        .padding(24)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(model.text(.configuration)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 8) {
                GridRow {
                    Text(model.text(.addChannel)).font(.subheadline.weight(.medium))
                    Text(model.text(.frequency)).font(.subheadline.weight(.medium))
                }
                GridRow {
                    HStack(spacing: 8) {
                        TextField(model.text(.channelPlaceholder), text: $model.channelInput)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit(model.addChannel)
                            .disabled(model.isAdding)
                            .accessibilityLabel(model.text(.youtubeChannel))
                        Button(model.text(.add), systemImage: "plus") { model.addChannel() }
                            .buttonStyle(.borderedProminent)
                            .disabled(model.isAdding || model.channelInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .frame(minWidth: 330, maxWidth: .infinity)

                    Picker(model.text(.check), selection: Binding(
                        get: { model.pollIntervalMinutes },
                        set: { model.pollIntervalMinutes = $0 }
                    )) {
                        ForEach(model.intervalOptions, id: \.self) { minutes in
                            Text(intervalText(minutes)).tag(minutes)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 172)
                }
                GridRow {
                    helperText
                    Color.clear.frame(width: 172, height: 1)
                }
            }
            .padding(14)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
    }

    @ViewBuilder
    private var helperText: some View {
        if model.isAdding {
            Label(model.text(.identifyingChannel), systemImage: "hourglass")
                .font(.caption).foregroundStyle(.secondary)
        } else if let error = model.errorMessage {
            Label(error, systemImage: "exclamationmark.triangle.fill")
                .font(.caption).foregroundStyle(.red).textSelection(.enabled)
        } else {
            Text(model.text(.addHint)).font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var channelSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(model.text(.channels)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Text("\(model.channels.count)").font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 24)

            if model.channels.isEmpty {
                ContentUnavailableView {
                    Label(model.text(.noChannels), systemImage: "play.rectangle.on.rectangle")
                } description: {
                    Text(model.text(.noChannelsDescription))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(model.channels) { channel in ChannelRow(channel: channel) }
                    .listStyle(.inset)
            }
        }
        .padding(.top, 4)
    }

    private var checkDescription: String {
        if model.isChecking { return model.text(.checking) }
        if let lastCheck = model.lastCheck {
            return model.text(.lastCheck, ["date": model.formattedDate(lastCheck)])
        }
        return model.statusMessage
    }

    private func intervalText(_ minutes: Int) -> String {
        minutes < 60
            ? model.text(.everyMinutes, ["minutes": "\(minutes)"])
            : model.text(.everyHours, ["hours": "\(minutes / 60)"])
    }
}

private struct ChannelRow: View {
    @EnvironmentObject private var model: AppModel
    let channel: MonitoredChannel

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: channel.isMuted ? "bell.slash.fill" : "bell.fill")
                .foregroundStyle(channel.isMuted ? Color.secondary : Color.red)
                .frame(width: 30, height: 30)
                .background((channel.isMuted ? Color.secondary : Color.red).opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(channel.name).font(.body.weight(.medium))
                Text(channel.isMuted ? model.text(.muted) : channelStatus)
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { model.openChannel(channel) } label: { Image(systemName: "arrow.up.right.square") }
                .buttonStyle(.borderless).help(model.text(.openChannel))
            Button { model.toggleMute(channel.id) } label: { Image(systemName: channel.isMuted ? "bell" : "bell.slash") }
                .buttonStyle(.borderless).help(model.text(channel.isMuted ? .enableNotifications : .muteChannel))
            Button(role: .destructive) { model.remove(channel.id) } label: { Image(systemName: "trash") }
                .buttonStyle(.borderless).help(model.text(.deleteChannel))
        }
        .padding(.vertical, 7)
    }

    private var channelStatus: String {
        let events = model.snapshot.events(for: channel.id)
        let live = events.count(where: { $0.status == .live })
        return model.eventSummary(live: live, scheduled: events.count - live)
    }
}

private struct NotificationsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var selectedChannelID: String?
    @State private var filter: EventTimeFilter = .all

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            filters
            Divider()
            notificationList
        }
        .navigationTitle(model.text(.notifications))
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(model.text(.notifications)).font(.title2.weight(.semibold))
                Text(model.text(.notificationHistoryDescription)).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            let count = model.notificationHistory.records.count
            Text(model.text(.eventCount, ["count": "\(count)", "suffix": count == 1 ? "" : "s"]))
                .font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(24)
    }

    private var filters: some View {
        HStack(spacing: 16) {
            Picker(model.text(.channel), selection: $selectedChannelID) {
                Text(model.text(.allChannels)).tag(String?.none)
                ForEach(historyChannels, id: \.id) { channel in Text(channel.name).tag(Optional(channel.id)) }
            }
            .frame(width: 220)
            Spacer()
            Picker(model.text(.state), selection: $filter) {
                Text(model.text(.all)).tag(EventTimeFilter.all)
                Text(model.text(.futurePlural)).tag(EventTimeFilter.scheduled)
                Text(model.text(.pastPlural)).tag(EventTimeFilter.past)
                Text(model.text(.liveNow)).tag(EventTimeFilter.live)
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 390)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private var notificationList: some View {
        if records.isEmpty {
            ContentUnavailableView {
                Label(emptyTitle, systemImage: "bell.slash")
            } description: {
                Text(emptyDescription)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List(records) { record in
                NotificationRow(record: record, state: model.temporalState(for: record)) {
                    model.openNotification(record)
                }
            }
            .listStyle(.inset)
        }
    }

    private var records: [NotificationRecord] {
        model.notificationRecords(channelID: selectedChannelID, filter: filter)
    }

    private var historyChannels: [(id: String, name: String)] {
        Dictionary(grouping: model.notificationHistory.records, by: \.channelID)
            .compactMap { id, records in records.first.map { (id: id, name: $0.channelName) } }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private var emptyTitle: String {
        model.text(model.notificationHistory.records.isEmpty ? .noNotifications : .noResults)
    }

    private var emptyDescription: String {
        model.text(model.notificationHistory.records.isEmpty ? .noNotificationsDescription : .noResultsDescription)
    }
}

private struct NotificationRow: View {
    @EnvironmentObject private var model: AppModel
    let record: NotificationRecord
    let state: EventTemporalState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 34, height: 34)
                    .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 9))
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Text(record.title).font(.body.weight(.medium)).lineLimit(1)
                        statusBadge
                    }
                    HStack(spacing: 6) {
                        Text(record.channelName).fontWeight(.medium)
                        Text("·")
                        Text(dateDescription)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                Spacer()
                if let scheduledStart = record.scheduledStart, state == .scheduled {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(model.text(.scheduledFor)).font(.caption2).foregroundStyle(.secondary)
                        Text(model.formattedDate(scheduledStart)).font(.caption.weight(.medium))
                    }
                }
                Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.tertiary)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(stateTitle), \(record.title), \(record.channelName)")
    }

    private var statusBadge: some View {
        Text(stateTitle.uppercased(with: Locale(identifier: model.language.localeIdentifier)))
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(color.opacity(0.11), in: Capsule())
    }

    private var stateTitle: String {
        switch state {
        case .live: model.text(.liveNow)
        case .scheduled: model.text(.future)
        case .past: model.text(.past)
        }
    }

    private var icon: String {
        switch state {
        case .live: "dot.radiowaves.left.and.right"
        case .scheduled: "calendar.badge.clock"
        case .past: "clock.arrow.circlepath"
        }
    }

    private var color: Color {
        switch state {
        case .live: .red
        case .scheduled: .orange
        case .past: .secondary
        }
    }

    private var dateDescription: String {
        model.text(record.notifiedAt == nil ? .detectedAt : .notifiedAt, ["date": model.formattedDate(record.displayDate)])
    }
}
