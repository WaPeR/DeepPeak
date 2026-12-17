# DeepPeak

[Español](README.md) | **English**

An iOS indicator for DeepSeek's **peak / off-peak** pricing in Spain time: at a glance you can tell whether DeepSeek is currently charging full price (red, peak) or 50 % less (green, off-peak), how long until the next switch, and you can get notified before it happens.

> Personal, unofficial project. Not affiliated with or endorsed by DeepSeek. Built on Windows with [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio), no Mac needed.

<p align="center">
  <img src="docs/screenshot.png" alt="DeepPeak main screen during off-peak hours" width="300">
  &nbsp;&nbsp;
  <img src="docs/icon.png" alt="DeepPeak icon" width="220">
</p>

## What it does

- **Live status** (updates every second): a green card when DeepSeek is in **off-peak** (discounted) hours or a red one during **peak** (full price), with a countdown to the next switch.
- **Spain time** in large text, with **China time** in small text right underneath, both ticking in real time.
- **Today's schedule**: today's peak windows and everything else as off-peak.
- **Upcoming changes**: the next peak/off-peak transitions with day and time.
- **Notifications** (local notifications):
  - when peak hours start or end («Cuando empieza o termina el horario» toggle);
  - advance warning, configurable to **5, 10, 15 or 30 minutes before**;
  - sound on or off;
  - scheduled for the next 6 days.
- **No scrolling on the main screen**: everything fits at once; scrolling only kicks in for extreme accessibility text sizes.
- **Custom icon**: the app's fish over the off-peak green of the UI, with a simple outline clock showing **11:00** (the start of off-peak hours in Spain in winter).

## DeepSeek schedule

Checked on the official pricing page on **2026-12-17**:

- **Peak**: Monday to Friday, `01:00–04:00` and `06:00–10:00` **UTC**.
  - Mainland Spain (CET, winter): `02:00–05:00` and `07:00–11:00`.
  - China (UTC+8): `09:00–12:00` and `14:00–18:00`.
- **Off-peak**: everything else (nights, weekends and Chinese holidays), at half price.
- **Chinese holidays** are off-peak all day. DeepSeek does not publish the list of dates, so `festivosChina` is empty in `Sources/DeepSeekSchedule.swift`; you can add any dates you want treated as holidays there (`"yyyy-MM-dd"`).

## Widget: pending

The **home screen widget is still pending**. SwiftWin Studio 0.1.2 only builds a single iPhone app and does not support app extensions (widgets), so it could not be included yet.

The pricing logic is deliberately isolated in `Sources/DeepSeekSchedule.swift`, **without importing SwiftUI**, so it can be reused as-is by the widget extension once support is available (for example via `xtool` inside WSL).

## Installation

1. Download the IPA from the latest release: [`DeepPeak-1.0-unsigned.ipa`](../../releases/latest).
2. The IPA is **unsigned**: sign and install it with your own Apple account using Sideloadly, AltStore or Plumesign.
3. With a free Apple account, the install **expires after 7 days** and has to be re-signed.

To build it yourself you need [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) on Windows and an iPhone connected over USB (iOS 17 or later):

```powershell
swiftwin build --ipa
```

The bundle id is `com.waper.deepseektarifa` and the current version is `1.0` (build `1`).

## Project layout

```text
DeepSeekTarifa/
├── swiftwin.toml                 # SwiftWin configuration (name, bundle id, version)
├── Sources/
│   ├── DeepSeekTarifaApp.swift   # App entry point
│   ├── ContentView.swift         # Main screen and cards
│   ├── DeepSeekSchedule.swift    # Peak/off-peak schedule logic (no SwiftUI)
│   ├── AjustesAvisos.swift       # Notification settings sheet
│   ├── Ajustes.swift             # Persisted preferences (UserDefaults)
│   └── Notificaciones.swift      # Local notification scheduling
├── Assets.xcassets/
│   └── AppIcon.appiconset/       # 1024×1024 icon
└── docs/                         # Screenshot and icon for the README
```

## Notes

- The app is iPhone-only (SwiftUI, iOS 17+); there is no iPad, Mac, watchOS or visionOS version.
- Notifications depend on the app being installed and notification permission being granted; after reinstalling or when the signature expires you have to grant permission again.
- DeepSeek and its marks belong to their respective owners.
