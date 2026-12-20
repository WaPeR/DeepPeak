# DeepPeak

[Español](README.md) | **English**

An iOS indicator for DeepSeek's **peak / off-peak** pricing in your **system's local time zone**: at a glance you can tell whether DeepSeek is currently charging full price (red, peak) or 50 % less (green, off-peak), how much the tokens of your chosen model cost, how long until the next switch, and you can get notified before it happens.

> Personal, unofficial project. Not affiliated with or endorsed by DeepSeek. Developed by **WaPeR** on Windows with [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio), no Mac needed.

<p align="center">
  <img src="docs/screenshot.png" alt="DeepPeak main screen during off-peak hours" width="240">
  &nbsp;&nbsp;
  <img src="docs/ajustes.png" alt="DeepPeak settings: model and editable prices" width="240">
  &nbsp;&nbsp;
  <img src="docs/avisos.png" alt="DeepPeak notifications settings" width="240">
  <br>
  <img src="docs/icon.png" alt="DeepPeak icon" width="180">
</p>

## What it does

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
  - when peak hours start or end («Cuando empieza o termina el horario» toggle);
  - advance warning, configurable to **5, 10, 15 or 30 minutes before**;
  - sound on or off;
  - scheduled for the next 6 days.
- **No scrolling on the main screen**: everything fits at once; scrolling only kicks in for extreme accessibility text sizes.
- **Custom header**: the «DeepPeak» title with a capsule holding the **Notifications** (bell) and **Settings** (gear) buttons on the same line.
- **Custom icon and branding**: DeepSeek's official whale logo in white over the off-peak green of the UI, with a simple outline clock showing **11:00** on the app icon and the same whale without the clock on the main card.

## DeepSeek schedule

Checked on the official pricing page on **2026-12-17**:

- **Peak**: Monday to Friday, `01:00–04:00` and `06:00–10:00` **UTC**.
  - Mainland Spain (CET, winter): `02:00–05:00` and `07:00–11:00`; one hour earlier in summer.
  - China (UTC+8): `09:00–12:00` and `14:00–18:00`.
- **Off-peak**: everything else (nights, weekends and Chinese holidays), at half price.
- The app shows all times in the **system time zone** and works out "days" using your local calendar.
- **Chinese holidays** are off-peak all day. The app includes the official **2027** dates in `festivosChina` (`Sources/DeepSeekSchedule.swift`), based on the Chinese State Council notice; for later years just add their dates (`"yyyy-MM-dd"`).

## Widget: pending

The **home screen widget is still pending**. SwiftWin Studio 0.1.2 only builds a single iPhone app and does not support app extensions (widgets), so it could not be included yet.

The pricing logic is deliberately isolated in `Sources/DeepSeekSchedule.swift`, **without importing SwiftUI**, so it can be reused as-is by the widget extension once support is available (for example via `xtool` inside WSL).

## Installation

1. Download the IPA from the release: [`DeepPeak-0.2.2-unsigned.ipa`](../../releases/latest).
2. The IPA is **unsigned**: sign and install it with your own Apple account using Sideloadly, AltStore or Plumesign.
3. With a free Apple account, the install **expires after 7 days** and has to be re-signed.

To build it yourself you need [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) on Windows and an iPhone connected over USB (iOS 17 or later):

```powershell
swiftwin build --ipa
```

The bundle id is `com.waper.deepseektarifa` and the current version is `0.2.2` (build `1`).

## Project layout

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
- Notifications depend on the app being installed and notification permission being granted; after reinstalling or when the signature expires you have to grant permission again.
- Prices are indicative and based on the rates published by DeepSeek; they can be edited in Settings.
- DeepSeek and its marks belong to their respective owners.
