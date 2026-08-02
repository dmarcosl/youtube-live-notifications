import Foundation
import YTNCore

func localizationTests() throws {
    try expect(AppIdentity.name == "YouTube Live Notifications", "centralizes the public app name")
    try expect(AppIdentity.version(shortVersion: "1.4.0", build: "5") == "1.4.0 (5)", "formats the version and build for About")
    try expect(
        AppIdentity.repositoryURL.absoluteString == "https://github.com/dmarcosl/youtube-live-notifications",
        "centralizes the public repository URL"
    )

    try expect(AppLanguage.preferred(from: ["ja-JP"]) == .japanese, "detects Japanese from regional settings")
    try expect(AppLanguage.preferred(from: ["es-MX"]) == .spanish, "detects regional Spanish variants")
    try expect(AppLanguage.preferred(from: ["fr-FR", "en-GB"]) == .english, "uses the first supported system language")
    try expect(AppLanguage.preferred(from: ["fr-FR"]) == .english, "uses English when macOS has no supported language")

    for language in AppLanguage.allCases {
        try expect(L10n.missingKeys(in: language).isEmpty, "includes every string in \(language.rawValue)")
    }

    try expect(L10n.text(.home, language: .spanish) == "Inicio", "translates navigation to Spanish")
    try expect(L10n.text(.home, language: .english) == "Home", "translates navigation to English")
    try expect(L10n.text(.home, language: .japanese) == "ホーム", "translates navigation to Japanese")
    for language in AppLanguage.allCases {
        try expect(
            L10n.text(.appName, language: language) == "YouTube Live Notifications",
            "uses the full app name in \(language.rawValue)"
        )
        try expect(!L10n.text(.aboutDescription, language: language).isEmpty, "includes About content in \(language.rawValue)")
        try expect(!L10n.text(.viewOnGitHub, language: language).isEmpty, "localizes the GitHub link in \(language.rawValue)")
    }

    try expect(
        L10n.text(.channelsIntervalPlural, language: .english, values: ["count": "3", "minutes": "15"]) == "3 channels · every 15 min",
        "interpolates counters in English"
    )
    try expect(
        L10n.text(.channelsIntervalPlural, language: .japanese, values: ["count": "3", "minutes": "15"]) == "3チャンネル・15分ごと",
        "interpolates counters without artificial Japanese plurals"
    )

    let date = Date(timeIntervalSince1970: 1_700_000_000)
    try expect(!L10n.dateTime(date, language: .spanish).isEmpty, "formats dates in Spanish")
    try expect(!L10n.dateTime(date, language: .english).isEmpty, "formats dates in English")
    try expect(!L10n.dateTime(date, language: .japanese).isEmpty, "formats dates in Japanese")
}
