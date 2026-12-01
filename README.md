# Wakey

Wakey is a lightweight macOS status bar assistant.

📖 [中文版](README_zh.md) | English

[![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)](https://swift.org)
[![macOS](https://img.shields.io/badge/macOS-14.0+-blue.svg)](https://developer.apple.com/macos/)
[![License](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

![Wakey — status bar assistant for macOS, iPhone and iPad](./docs/readme-preview-en.webp)

## ✨ Features

Wakey is designed to be your capable macOS status bar assistant, offering the following core capabilities:

- **Caffeinate Control**: Prevent system sleep with a single click, featuring flexible modes and timers to ensure important tasks aren't interrupted.
- **Break Reminders**: Eye Care, Hydration and Stretch reminders with configurable intervals and a full-screen break overlay on every display.
- **Status Bar Assistant**: Persistent access to features directly from the menu bar, without switching context.
- **Modular Design**: Built with a plugin-based architecture, making it easy to extend with new features.
- **Personalized Experience**: Enable or disable features in settings to tailor Wakey to your specific needs.

## 📋 Requirements

- macOS 14.0+
- Xcode 16.0+
- Swift 6.0+

## 🛠 Development

```sh
open Wakey.xcodeproj   # select the Wakey scheme and run
```

### Project layout

- `WakeyApp/` — app target, `Wakey-Info.plist` and assets
- `Packages/FactoryWakey/` — kernel and plugin assembly used by the app
- `Packages/Plugin*`, `Packages/Provider*` — first-party plugins and providers
- `docs/metadata/` — App Store metadata (keywords, description)

### Tests

Each feature package has its own test target:

```sh
cd Packages/PluginSettingGeneral
swift test
```

Run every package's suite:

```sh
./scripts/test-all-packages.sh
```

UI tests live in `WakeyUITests/` and run from Xcode against a built app.

## 📄 License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.

## 🌐 Our Other Projects

- [**Lumi**](https://github.com/CofficLab/Lumi) — AI-powered personal desktop assistant for macOS
- [**Lode**](https://github.com/CofficLab/Lode) — Native macOS database manager for SQLite, MySQL, PostgreSQL, and Redis
- [**GitOK**](https://github.com/CofficLab/GitOK) — Comprehensive Git project management tool
- [**Ticktone**](https://github.com/CofficLab/Ticktone) — Precise metronome for macOS and iOS
- [**Cisum**](https://github.com/CofficLab/Cisum) — Music player for Apple platforms
- [**Kuzee**](https://github.com/CofficLab/Kuzee) — Lightweight note-taking application
- [**BookletMaker**](https://github.com/CofficLab/BookletMaker) — Cross-platform PDF booklet creation utility
- [**Playmoment**](https://github.com/CofficLab/Playmoment) — Cross-platform mini-game collection
