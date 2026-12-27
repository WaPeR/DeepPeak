<p align="center">
  <img src="docs/icon.png" alt="DeepPeak icon" width="96" height="96">
</p>

<h1 align="center">DeepPeak</h1>

<p align="center"><strong>DeepSeek's peak / off-peak pricing on your iPhone, in your local time.</strong></p>

<p align="center">
  <a href="https://github.com/WaPeR/DeepPeak/releases/latest"><img src="https://img.shields.io/github/v/release/WaPeR/DeepPeak?style=flat-square&amp;color=7b5cff&amp;label=release" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2ee6a8?style=flat-square" alt="License: MIT"></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/platform-iOS%2017%2B-0078d4?style=flat-square&amp;logo=apple&amp;logoColor=white" alt="Platform: iOS 17+"></a>
  <a href="#development"><img src="https://img.shields.io/badge/built%20with-SwiftUI-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Built with SwiftUI"></a>
</p>

<p align="center"><a href="README.md">Español</a> · <strong>English</strong></p>

## Screenshots

<p align="center">
  <img src="docs/screenshot.png" width="27%" alt="DeepPeak main screen during off-peak hours">
  &nbsp;
  <img src="docs/ajustes.png" width="27%" alt="DeepPeak settings: model and editable prices">
  &nbsp;
  <img src="docs/avisos.png" width="27%" alt="DeepPeak notifications: when and how far in advance to warn you">
</p>

<p align="center"><em>DeepPeak main screen, Settings and Notifications on an iPhone 13 Pro. Settings shows a custom rate at half the official price.</em></p>

## What it is

DeepPeak is an iOS indicator for DeepSeek's **peak / off-peak** pricing in your **system's local time zone**: at a glance you can tell whether DeepSeek is currently charging full price (red, peak) or 50 % less (green, off-peak), how much the tokens of your chosen model cost, how long until the next switch, and you can get notified before it happens.

> Personal, unofficial project. Not affiliated with or endorsed by DeepSeek. Developed by **WaPeR** on Windows with [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio), no Mac needed.

## Features

- **Live status** (updates every second): a green card when DeepSeek is in **off-peak** (discounted) hours or a red one during **peak** (full price), with a countdown to the next switch.
- **Local time** in large text, following the **system time zone** (no longer fixed to Spain time) with **China time** in small text right underneath.
- **Current price** of the selected model below the status: **Input**, **Output** and **Cache hit** in US dollars per 1M tokens. Peak shows the full price and off-peak shows exactly half.
- **Three models** to choose from in Settings:
  - **DeepSeek V4.1 Flash 1214** and **DeepSeek V4.1 Flash 1017**: `$0.30 / $1.20 / $0.006` per 1M tokens at peak.
  - **DeepSeek V4 Pro 0813**: `$1.32 / $3.96 / $0.044` per 1M tokens at peak.
  - The choice is saved and drives the main screen.
- **Editable prices**: in Settings you can change Input, Output and Cache hit for each model if you get better prices. Official prices are used by default; clearing a field restores the official one. Off-peak always applies half, with up to 4 decimals so amounts such as `$0.0015` are shown.
- **Language by region**: the interface and notifications are in **Spanish** when the system region is **Spain** and in **English** for any other region.
- **Today's schedule**: today's peak windows and everything else as off-peak, in your local time. When the whole day is off-peak, it shows why: "all day · Weekend" or "all day · Chinese holiday".
- **Upcoming changes**: the next peak/off-peak transitions with local day and time.
- **Notifications** (local notifications):
  - when peak hours start or end (“When the schedule starts or ends” toggle);
  - advance warning, configurable to **5, 10, 15 or 30 minutes before**;
  - sound on or off;
  - scheduled for the next 6 days.
- **No scrolling on the main screen**: everything fits at once; scrolling only kicks in for extreme accessibility text sizes.
- **Custom header**: the “DeepPeak” title with a capsule holding the **Notifications** (bell) and **Settings** (gear) buttons on the same line.
- **Custom icon and branding**: DeepSeek's official whale logo in white over the off-peak green of the UI, with a simple outline clock showing **11:00** on the app icon and the same whale without the clock on the main card.

## DeepSeek schedule

Checked on the official pricing page on **2026-12-17**:

- **Peak**: Monday to Friday, `01:00–04:00` and `06:00–10:00` **UTC**.
  - Mainland Spain (CET, winter): `02:00–05:00` and `07:00–11:00`; one hour earlier in summer.
  - China (UTC+8): `09:00–12:00` and `14:00–18:00`.
- **Off-peak**: everything else (nights, weekends and Chinese holidays), at half price.
- The app shows all times in the **system time zone** and works out "days" using your local calendar.
- **Chinese holidays** are off-peak all day. The app includes the official **2027** dates in `festivosChina` (`Sources/DeepSeekSchedule.swift`), based on the Chinese State Council notice; for later years just add their dates (`"yyyy-MM-dd"`).

## Requirements

- iPhone with iOS 17 or later (the app is iPhone-only).
- An Apple account and a signing tool (Sideloadly, AltStore or Plumesign) to install the unsigned IPA.
- To build it yourself: [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) on Windows and an iPhone connected over USB.

## Installation

1. Download the IPA from the release: [`DeepPeak-0.2.2-unsigned.ipa`](https://github.com/WaPeR/DeepPeak/releases/latest).
2. The IPA is **unsigned**: sign and install it with your own Apple account using Sideloadly, AltStore or Plumesign.
3. With a free Apple account, the install **expires after 7 days** and has to be re-signed.

## Usage

- Open the app: the main card switches between **green (off-peak)** and **red (peak)** and the countdown shows how long until the next change.
- Tap the **bell** in the header to configure notifications and the **gear** to open Settings.
- In **Settings** choose the model, edit the prices (Input, Output and Cache hit) if you get better rates and check the version. Official prices are used by default; clearing a field restores the official one.
- In **Notifications** enable “Notify me about rate changes”, sound, the start/end-of-hours alert and the lead time (5, 10, 15 or 30 minutes). Grant notification permission the first time.

## Privacy and security

- **Everything stays on the iPhone**: prices and settings are stored on the device; the app has no server of its own and sends no data to third parties.
- **No accounts**: there is no sign-up or sign-in.
- **Local notifications**: notifications are scheduled on the iPhone itself; they depend on the app being installed with permission granted, and after reinstalling or when the signature expires you have to grant permission again.
- **Indicative prices**: based on the rates published by DeepSeek and editable in Settings.
- DeepSeek and its marks belong to their respective owners.

## Development

### Build from source

To build it yourself you need [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) on Windows and an iPhone connected over USB (iOS 17 or later):

```powershell
swiftwin build --ipa
```

The bundle id is `com.waper.deepseektarifa` and the current version is `0.2.2` (build `1`).

### Project layout

```text
DeepSeekTarifa/
├── swiftwin.toml                 # SwiftWin configuration (name, bundle id, version)
├── Sources/
│   ├── DeepSeekTarifaApp.swift   # App entry point
│   ├── ContentView.swift         # Main screen, header and cards
│   ├── DeepSeekSchedule.swift    # Peak/off-peak schedule logic (no SwiftUI) and local formatting
│   ├── ModeloDeepSeek.swift      # Available models and official rates
│   ├── Textos.swift              # Spanish / English texts based on region
│   ├── Ajustes.swift             # Persisted preferences (model, prices, notifications)
│   ├── AjustesGenerales.swift    # Settings sheet: model, editable prices and about
│   ├── AjustesAvisos.swift       # Notification settings sheet
│   └── Notificaciones.swift      # Local notification scheduling
├── Assets.xcassets/
│   ├── AppIcon.appiconset/       # 1024×1024 icon (whale + 11:00 clock)
│   └── Ballena.imageset/         # White whale without clock for the main screen
└── docs/                         # Screenshots and icon for the README
```

## Notes

- The app is iPhone-only (SwiftUI, iOS 17+); there is no iPad, Mac, watchOS or visionOS version.

### Widget: pending

The **home screen widget is still pending**. SwiftWin Studio 0.1.2 only builds a single iPhone app and does not support app extensions (widgets), so it could not be included yet.

The pricing logic is deliberately isolated in `Sources/DeepSeekSchedule.swift`, **without importing SwiftUI**, so it can be reused as-is by the widget extension once support is available (for example via `xtool` inside WSL).

## License

MIT © 2026 Jose Angel (WaPeR). See [LICENSE](LICENSE).
