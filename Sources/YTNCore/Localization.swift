import Foundation

public enum AppIdentity {
    public static let name = "YouTube Live Notifications"
    public static let repositoryURL = URL(string: "https://github.com/dmarcosl/youtube-live-notifications")!

    public static func version(shortVersion: String?, build: String?) -> String {
        let version = shortVersion ?? "—"
        guard let build, !build.isEmpty else { return version }
        return "\(version) (\(build))"
    }
}

public enum AppLanguage: String, Codable, CaseIterable, Identifiable, Sendable {
    case spanish = "es"
    case english = "en"
    case japanese = "ja"

    public var id: Self { self }

    public var localeIdentifier: String {
        switch self {
        case .spanish: "es_ES"
        case .english: "en_US"
        case .japanese: "ja_JP"
        }
    }

    public static func preferred(from identifiers: [String]) -> AppLanguage {
        guard let identifier = identifiers.first else { return .english }
        let languageCode = identifier
            .replacingOccurrences(of: "_", with: "-")
            .split(separator: "-")
            .first?
            .lowercased()

        switch languageCode {
        case "es": return .spanish
        case "ja": return .japanese
        case "en": return .english
        default: return .english
        }
    }
}

public enum LocalizationKey: String, CaseIterable, Sendable {
    case appName
    case openYTN, checkNow, channelsIntervalSingular, channelsIntervalPlural, quitYTN
    case home, notifications, about, youtubeLive, language, languageSpanish, languageEnglish, languageJapanese
    case yourChannels, homeDescription, configuration, addChannel, channelPlaceholder, youtubeChannel
    case add, identifyingChannel, addHint, frequency, check, everyMinutes, everyHours, channels
    case noChannels, noChannelsDescription, checking, lastCheck, muted, noActiveStreams
    case liveOnly, scheduledOnly, liveAndScheduled, openChannel, enableNotifications, muteChannel, deleteChannel
    case notificationHistoryDescription, eventCount, channel, allChannels, state, all, futurePlural, pastPlural, liveNow
    case noNotifications, noResults, noNotificationsDescription, noResultsDescription
    case scheduledFor, future, past, detectedAt, notifiedAt
    case ready, writeChannel, channelAdded, addFirstChannel, channelRemoved, allUpToDate
    case newNotices, partialCheck, queryFailed
    case permissionsChecking, notificationsActive, notificationsCompatible, notificationsDisabled
    case compatibleDetail, deniedDetail, notificationDisabledError, notificationCheckingError
    case channelIsLive, scheduledOnChannel, liveNowSubtitle, upcomingStream, compatibleServiceError
    case channelInputEmpty, channelInputUnsupported, duplicateChannel
    case initialDataMissing, invalidInitialData, channelIdentityMissing
    case youtubeInvalidResponse, youtubeHTTPStatus, youtubeInvalidText
    case aboutTagline, aboutDescription, aboutAlertsTitle, aboutAlertsDescription
    case aboutLocalTitle, aboutLocalDescription, aboutNativeTitle, aboutNativeDescription
    case aboutDetails, version, platform, platformValue, storage, storageValue, apiAccess, apiAccessValue
    case aboutDisclaimer, copyright, viewOnGitHub
}

public enum L10n {
    public static func text(
        _ key: LocalizationKey,
        language: AppLanguage,
        values: [String: String] = [:]
    ) -> String {
        var result = translations[language]?[key] ?? translations[.spanish]?[key] ?? key.rawValue
        for (name, value) in values {
            result = result.replacingOccurrences(of: "{\(name)}", with: value)
        }
        return result
    }

    public static func missingKeys(in language: AppLanguage) -> [LocalizationKey] {
        LocalizationKey.allCases.filter { translations[language]?[$0] == nil }
    }

    public static func dateTime(_ date: Date, language: AppLanguage) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: language.localeIdentifier)
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private static let translations: [AppLanguage: [LocalizationKey: String]] = [
        .spanish: [
            .appName: "YouTube Live Notifications",
            .openYTN: "Abrir YouTube Live Notifications", .checkNow: "Comprobar ahora",
            .channelsIntervalSingular: "{count} canal · cada {minutes} min",
            .channelsIntervalPlural: "{count} canales · cada {minutes} min", .quitYTN: "Salir de YouTube Live Notifications",
            .home: "Inicio", .notifications: "Notificaciones", .about: "Acerca de", .youtubeLive: "YouTube Live", .language: "Idioma",
            .languageSpanish: "Español", .languageEnglish: "English", .languageJapanese: "日本語",
            .yourChannels: "Tus canales", .homeDescription: "Añade canales y la app comprobará sus próximos directos.",
            .configuration: "CONFIGURACIÓN", .addChannel: "Añadir canal", .channelPlaceholder: "@handle o enlace del canal",
            .youtubeChannel: "Canal de YouTube", .add: "Añadir", .identifyingChannel: "Identificando el canal…",
            .addHint: "Puedes pegar un canal de YouTube o escribir su @handle.", .frequency: "Frecuencia",
            .check: "Comprobar", .everyMinutes: "Cada {minutes} min", .everyHours: "Cada {hours} h", .channels: "CANALES",
            .noChannels: "Aún no hay canales", .noChannelsDescription: "Añade un canal para empezar a vigilar sus directos.",
            .checking: "Comprobando…", .lastCheck: "Última comprobación: {date}", .muted: "Silenciado",
            .noActiveStreams: "Sin directos activos", .liveOnly: "{count} en directo", .scheduledOnly: "{count} programado{suffix}",
            .liveAndScheduled: "{live} en directo · {scheduled} programado{suffix}", .openChannel: "Abrir canal en YouTube",
            .enableNotifications: "Activar notificaciones", .muteChannel: "Silenciar canal", .deleteChannel: "Eliminar canal",
            .notificationHistoryDescription: "Historial de directos detectados, del más reciente al más antiguo.",
            .eventCount: "{count} evento{suffix}", .channel: "Canal", .allChannels: "Todos los canales", .state: "Estado",
            .all: "Todos", .futurePlural: "Futuros", .pastPlural: "Pasados", .liveNow: "En curso",
            .noNotifications: "Aún no hay notificaciones", .noResults: "No hay resultados",
            .noNotificationsDescription: "Los directos detectados aparecerán aquí después de la próxima comprobación.",
            .noResultsDescription: "Prueba con otro canal o estado.", .scheduledFor: "Programado para", .future: "Futuro",
            .past: "Pasado", .detectedAt: "Detectado el {date}", .notifiedAt: "Notificado el {date}",
            .ready: "Preparado", .writeChannel: "Escribe un @handle o pega el enlace de un canal.",
            .channelAdded: "Canal añadido", .addFirstChannel: "Añade tu primer canal", .channelRemoved: "Canal eliminado",
            .allUpToDate: "Todo al día", .newNotices: "{count} aviso{suffix} nuevo{suffix}",
            .partialCheck: "Comprobación parcial", .queryFailed: "No se pudo consultar: {channels}.",
            .permissionsChecking: "Comprobando permisos…", .notificationsActive: "Notificaciones activas",
            .notificationsCompatible: "Notificaciones activas · modo compatible", .notificationsDisabled: "Notificaciones desactivadas",
            .compatibleDetail: "macOS no autorizó la app firmada localmente; se usará el servicio de notificaciones del sistema.",
            .deniedDetail: "Actívalas en Ajustes del Sistema para recibir avisos.",
            .notificationDisabledError: "Las notificaciones están desactivadas en macOS.",
            .notificationCheckingError: "macOS todavía está comprobando los permisos de notificación.",
            .channelIsLive: "{channel} está en directo", .scheduledOnChannel: "Directo programado en {channel}",
            .liveNowSubtitle: "En directo ahora", .upcomingStream: "Próximo directo",
            .compatibleServiceError: "El servicio compatible de macOS devolvió el código {code}.",
            .channelInputEmpty: "Escribe un canal o pega su enlace.",
            .channelInputUnsupported: "Usa un enlace de canal de YouTube o un @handle.",
            .duplicateChannel: "Este canal ya está en tu lista.", .initialDataMissing: "YouTube no devolvió información del canal.",
            .invalidInitialData: "YouTube devolvió una respuesta que no se pudo leer.",
            .channelIdentityMissing: "No se pudo identificar el canal.",
            .youtubeInvalidResponse: "YouTube no respondió correctamente.",
            .youtubeHTTPStatus: "YouTube respondió con el código {code}.",
            .youtubeInvalidText: "La respuesta de YouTube no era texto válido.",
            .aboutTagline: "Directos de YouTube, sin ruido.",
            .aboutDescription: "Una utilidad nativa de macOS que vigila tus canales y te avisa una sola vez cuando aparece un directo programado o en curso.",
            .aboutAlertsTitle: "Avisos precisos", .aboutAlertsDescription: "Una única notificación por evento y canal.",
            .aboutLocalTitle: "Privacidad local", .aboutLocalDescription: "Canales, preferencias e historial permanecen en este Mac.",
            .aboutNativeTitle: "Nativa de macOS", .aboutNativeDescription: "Vive en la barra de menús y usa las notificaciones del sistema.",
            .aboutDetails: "DETALLES", .version: "Versión", .platform: "Plataforma", .platformValue: "macOS 15 o posterior",
            .storage: "Datos", .storageValue: "Almacenamiento local", .apiAccess: "Acceso a YouTube", .apiAccessValue: "Sin cuenta ni clave API",
            .aboutDisclaimer: "Proyecto independiente. YouTube es una marca de Google LLC y esta aplicación no está afiliada ni respaldada por YouTube o Google.",
            .copyright: "© 2026 YouTube Live Notifications", .viewOnGitHub: "Ver el proyecto en GitHub"
        ],
        .english: [
            .appName: "YouTube Live Notifications",
            .openYTN: "Open YouTube Live Notifications", .checkNow: "Check now",
            .channelsIntervalSingular: "{count} channel · every {minutes} min",
            .channelsIntervalPlural: "{count} channels · every {minutes} min", .quitYTN: "Quit YouTube Live Notifications",
            .home: "Home", .notifications: "Notifications", .about: "About", .youtubeLive: "YouTube Live", .language: "Language",
            .languageSpanish: "Español", .languageEnglish: "English", .languageJapanese: "日本語",
            .yourChannels: "Your channels", .homeDescription: "Add channels and the app will check their upcoming live streams.",
            .configuration: "SETTINGS", .addChannel: "Add channel", .channelPlaceholder: "@handle or channel link",
            .youtubeChannel: "YouTube channel", .add: "Add", .identifyingChannel: "Finding the channel…",
            .addHint: "Paste a YouTube channel or enter its @handle.", .frequency: "Frequency",
            .check: "Check", .everyMinutes: "Every {minutes} min", .everyHours: "Every {hours} hr", .channels: "CHANNELS",
            .noChannels: "No channels yet", .noChannelsDescription: "Add a channel to start monitoring its live streams.",
            .checking: "Checking…", .lastCheck: "Last checked: {date}", .muted: "Muted",
            .noActiveStreams: "No active live streams", .liveOnly: "{count} live", .scheduledOnly: "{count} scheduled",
            .liveAndScheduled: "{live} live · {scheduled} scheduled", .openChannel: "Open channel on YouTube",
            .enableNotifications: "Enable notifications", .muteChannel: "Mute channel", .deleteChannel: "Delete channel",
            .notificationHistoryDescription: "Detected live-stream history, newest first.",
            .eventCount: "{count} event{suffix}", .channel: "Channel", .allChannels: "All channels", .state: "Status",
            .all: "All", .futurePlural: "Upcoming", .pastPlural: "Past", .liveNow: "Live now",
            .noNotifications: "No notifications yet", .noResults: "No results",
            .noNotificationsDescription: "Detected live streams will appear here after the next check.",
            .noResultsDescription: "Try another channel or status.", .scheduledFor: "Scheduled for", .future: "Upcoming",
            .past: "Past", .detectedAt: "Detected {date}", .notifiedAt: "Notified {date}",
            .ready: "Ready", .writeChannel: "Enter an @handle or paste a channel link.",
            .channelAdded: "Channel added", .addFirstChannel: "Add your first channel", .channelRemoved: "Channel removed",
            .allUpToDate: "All up to date", .newNotices: "{count} new notification{suffix}",
            .partialCheck: "Partial check", .queryFailed: "Could not check: {channels}.",
            .permissionsChecking: "Checking permissions…", .notificationsActive: "Notifications enabled",
            .notificationsCompatible: "Notifications enabled · compatibility mode", .notificationsDisabled: "Notifications disabled",
            .compatibleDetail: "macOS did not authorize the locally signed app; the system notification service will be used.",
            .deniedDetail: "Enable them in System Settings to receive alerts.",
            .notificationDisabledError: "Notifications are disabled in macOS.",
            .notificationCheckingError: "macOS is still checking notification permissions.",
            .channelIsLive: "{channel} is live", .scheduledOnChannel: "Live stream scheduled on {channel}",
            .liveNowSubtitle: "Live now", .upcomingStream: "Upcoming live stream",
            .compatibleServiceError: "The macOS compatibility service returned code {code}.",
            .channelInputEmpty: "Enter a channel or paste its link.",
            .channelInputUnsupported: "Use a YouTube channel link or an @handle.",
            .duplicateChannel: "This channel is already in your list.", .initialDataMissing: "YouTube did not return channel information.",
            .invalidInitialData: "YouTube returned a response that could not be read.",
            .channelIdentityMissing: "The channel could not be identified.",
            .youtubeInvalidResponse: "YouTube did not respond correctly.",
            .youtubeHTTPStatus: "YouTube returned status code {code}.",
            .youtubeInvalidText: "The YouTube response was not valid text.",
            .aboutTagline: "YouTube live streams, without the noise.",
            .aboutDescription: "A native macOS utility that watches your channels and alerts you once when a scheduled or active live stream appears.",
            .aboutAlertsTitle: "Precise alerts", .aboutAlertsDescription: "One notification per event and channel.",
            .aboutLocalTitle: "Local privacy", .aboutLocalDescription: "Channels, preferences, and history stay on this Mac.",
            .aboutNativeTitle: "Native to macOS", .aboutNativeDescription: "Lives in the menu bar and uses system notifications.",
            .aboutDetails: "DETAILS", .version: "Version", .platform: "Platform", .platformValue: "macOS 15 or later",
            .storage: "Data", .storageValue: "Stored locally", .apiAccess: "YouTube access", .apiAccessValue: "No account or API key",
            .aboutDisclaimer: "Independent project. YouTube is a trademark of Google LLC. This app is not affiliated with or endorsed by YouTube or Google.",
            .copyright: "© 2026 YouTube Live Notifications", .viewOnGitHub: "View project on GitHub"
        ],
        .japanese: [
            .appName: "YouTube Live Notifications",
            .openYTN: "YouTube Live Notificationsを開く", .checkNow: "今すぐ確認",
            .channelsIntervalSingular: "{count}チャンネル・{minutes}分ごと",
            .channelsIntervalPlural: "{count}チャンネル・{minutes}分ごと", .quitYTN: "YouTube Live Notificationsを終了",
            .home: "ホーム", .notifications: "通知", .about: "このアプリについて", .youtubeLive: "YouTubeライブ", .language: "言語",
            .languageSpanish: "Español", .languageEnglish: "English", .languageJapanese: "日本語",
            .yourChannels: "チャンネル", .homeDescription: "チャンネルを追加すると、次回のライブ配信を確認します。",
            .configuration: "設定", .addChannel: "チャンネルを追加", .channelPlaceholder: "@ハンドルまたはチャンネルURL",
            .youtubeChannel: "YouTubeチャンネル", .add: "追加", .identifyingChannel: "チャンネルを確認中…",
            .addHint: "YouTubeチャンネルのURLを貼り付けるか、@ハンドルを入力してください。", .frequency: "確認頻度",
            .check: "確認", .everyMinutes: "{minutes}分ごと", .everyHours: "{hours}時間ごと", .channels: "チャンネル",
            .noChannels: "チャンネルはまだありません", .noChannelsDescription: "チャンネルを追加してライブ配信の監視を始めましょう。",
            .checking: "確認中…", .lastCheck: "最終確認：{date}", .muted: "ミュート中",
            .noActiveStreams: "ライブ配信はありません", .liveOnly: "ライブ中 {count}件", .scheduledOnly: "予定 {count}件",
            .liveAndScheduled: "ライブ中 {live}件・予定 {scheduled}件", .openChannel: "YouTubeでチャンネルを開く",
            .enableNotifications: "通知を有効にする", .muteChannel: "チャンネルをミュート", .deleteChannel: "チャンネルを削除",
            .notificationHistoryDescription: "検出したライブ配信を新しい順に表示します。",
            .eventCount: "{count}件", .channel: "チャンネル", .allChannels: "すべてのチャンネル", .state: "状態",
            .all: "すべて", .futurePlural: "予定", .pastPlural: "終了", .liveNow: "ライブ中",
            .noNotifications: "通知はまだありません", .noResults: "該当する結果はありません",
            .noNotificationsDescription: "検出されたライブ配信は次回の確認後にここへ表示されます。",
            .noResultsDescription: "別のチャンネルまたは状態を選択してください。", .scheduledFor: "配信予定",
            .future: "予定", .past: "終了", .detectedAt: "{date}に検出", .notifiedAt: "{date}に通知",
            .ready: "準備完了", .writeChannel: "@ハンドルを入力するか、チャンネルURLを貼り付けてください。",
            .channelAdded: "チャンネルを追加しました", .addFirstChannel: "最初のチャンネルを追加してください",
            .channelRemoved: "チャンネルを削除しました", .allUpToDate: "最新の状態です", .newNotices: "新しい通知 {count}件",
            .partialCheck: "一部のみ確認しました", .queryFailed: "確認できませんでした：{channels}。",
            .permissionsChecking: "権限を確認中…", .notificationsActive: "通知は有効です",
            .notificationsCompatible: "通知は有効です・互換モード", .notificationsDisabled: "通知は無効です",
            .compatibleDetail: "ローカル署名されたアプリがmacOSで許可されなかったため、システム通知サービスを使用します。",
            .deniedDetail: "通知を受け取るにはシステム設定で有効にしてください。",
            .notificationDisabledError: "macOSの通知が無効です。",
            .notificationCheckingError: "macOSが通知権限を確認中です。",
            .channelIsLive: "{channel}がライブ配信中", .scheduledOnChannel: "{channel}でライブ配信を予定",
            .liveNowSubtitle: "ライブ配信中", .upcomingStream: "今後のライブ配信",
            .compatibleServiceError: "macOS互換サービスがコード{code}を返しました。",
            .channelInputEmpty: "チャンネルを入力するか、URLを貼り付けてください。",
            .channelInputUnsupported: "YouTubeチャンネルのURLまたは@ハンドルを使用してください。",
            .duplicateChannel: "このチャンネルはすでにリストにあります。", .initialDataMissing: "YouTubeからチャンネル情報を取得できませんでした。",
            .invalidInitialData: "YouTubeの応答を読み取れませんでした。", .channelIdentityMissing: "チャンネルを特定できませんでした。",
            .youtubeInvalidResponse: "YouTubeから正しい応答がありませんでした。",
            .youtubeHTTPStatus: "YouTubeがステータスコード{code}を返しました。",
            .youtubeInvalidText: "YouTubeの応答が有効なテキストではありませんでした。",
            .aboutTagline: "YouTubeライブ配信を、もっとシンプルに。",
            .aboutDescription: "登録したチャンネルを監視し、予定または配信中のライブが見つかったときに一度だけ通知するmacOSネイティブアプリです。",
            .aboutAlertsTitle: "正確な通知", .aboutAlertsDescription: "イベントとチャンネルごとに一度だけ通知します。",
            .aboutLocalTitle: "ローカルで安全", .aboutLocalDescription: "チャンネル、設定、履歴はこのMac内に保存されます。",
            .aboutNativeTitle: "macOSネイティブ", .aboutNativeDescription: "メニューバーに常駐し、システム通知を使用します。",
            .aboutDetails: "詳細", .version: "バージョン", .platform: "プラットフォーム", .platformValue: "macOS 15以降",
            .storage: "データ", .storageValue: "ローカル保存", .apiAccess: "YouTubeへのアクセス", .apiAccessValue: "アカウント・APIキー不要",
            .aboutDisclaimer: "独立したプロジェクトです。YouTubeはGoogle LLCの商標であり、本アプリはYouTubeまたはGoogleと提携・承認されたものではありません。",
            .copyright: "© 2026 YouTube Live Notifications", .viewOnGitHub: "GitHubでプロジェクトを見る"
        ]
    ]
}
