# YouTube Live Notifications

A lightweight native macOS menu bar app that watches YouTube channels and sends one system notification when a scheduled or active live stream is detected.

[View the source code on GitHub](https://github.com/dmarcosl/youtube-live-notifications)

## Features

- Add channels using an `@handle` or channel URL.
- Detect scheduled and currently active live streams.
- Send one notification per event and channel.
- Mute or remove individual channels.
- Browse persistent notification history and filter it by channel or status.
- Switch the interface and notifications between English, Spanish, and Japanese.
- Keep all channels, preferences, and history locally on your Mac.
- Work without a YouTube account, server, or Google API key.

## Requirements

- macOS 15 or later
- Apple Command Line Tools

## Build

```bash
git clone https://github.com/dmarcosl/youtube-live-notifications.git
cd youtube-live-notifications
./Scripts/build-app.sh
open "dist/YouTube Live Notifications.app"
```

The app runs without a Dock icon. Open it from the menu bar and choose **Open YouTube Live Notifications**.

## Tests

```bash
swift run YTNCoreTests
./Tests/ReleasePackagingTests.sh
./Tests/RepositoryHygieneTests.sh
```

## Releases

Build artifacts in `dist/` are generated locally and are intentionally not committed. See [RELEASING.md](RELEASING.md) for the first GitHub push, versioning, release automation, and macOS signing notes.

## Privacy

The app only reads public YouTube channel pages. It does not use login credentials or session cookies, and all app data is stored locally.

## Disclaimer

YouTube is a trademark of Google LLC. This independent project is not affiliated with or endorsed by YouTube or Google.
