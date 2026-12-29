# MCWF27A

_**app is not under active development**_

A custom Garmin vivoactive 6 watch face written in [Monkey C](https://developer.garmin.com/connect-iq/monkey-c/) with the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/).

## Features

- Three layouts: Two Columns with metric bars, Circular Gauges with orbiting metric arcs, and Digital Hybrid with split digital time, a minute ring, and configurable metric widgets.
- Time, date, steps, heart rate, battery, stress, respiration, body battery, and compass; unavailable readings use a placeholder.
- Separate settings for Date, Day, Hour, and Minute colors, plus Accent Color and Data Color for Digital Hybrid.
- Simplified, dimmed display in low-power sleep mode.

## Settings

Open the watch’s **Watch Face** options for MCWF27A and choose **Settings**. If the face is active, return to its options first. The on-wrist launcher shows **Tap to edit settings**; tap or press Select/Menu to open the menu. Use the watch’s Back control to return to the face options, then choose **Apply** to activate the face. **Apply** and **Delete** are face-picker actions, not settings. If necessary, look under **Edit → Settings**.

The on-wrist menu for sideloaded builds cycles through:

- **Accent Color** — colors Digital Hybrid’s major outer minute-ring marks; default White.
- **Data Color** — colors Digital Hybrid metric widgets and graphs; default Soft Green.
- **Layout** — Two Columns, Circular Gauges, or Digital Hybrid.
- **Metrics to Show** — All Metrics (default), Steps & Battery, Heart & Stress, Body Battery, or Compass.

Device issue: changing Accent Color or Data Color has been observed not to produce the expected visible update. This is an observed device issue, not intended behavior or a verified result across devices; the app still requests a redraw after a selection.

Date, Day, Hour, and Minute colors remain independent settings. Their defaults are Amber, Sky Blue, White, and Blue. Connect IQ phone-side settings may not be available for sideloaded builds without a store record; use the watch’s settings menu. The on-wrist menu is included in the installed app and does not require a companion `.prg` file.

## Development

Use the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the supported device definitions, and optionally [VS Code](https://code.visualstudio.com/) with the Connect IQ extension. In VS Code, use **Monkey C: Build for Device** to build or **Monkey C: Run Product** to launch the simulator for `vivoactive6`. See the [development guide](doc/development.md) for platform-neutral build and validation guidance.

## Install on the watch

For USB sideloading, build a fresh `.prg` for the physical `vivoactive6` target, connect the watch using a USB data cable, and copy the build to `GARMIN\APPS\GARMINMCWF27A.PRG` on the watch. Safely eject the drive; after verification, find the face under **Watch Face → Connect IQ**. To update it, replace the existing file with the new build.

The app must be signed with the developer key registered on the watch; keep developer keys private and out of version control. The Connect IQ extension can also deploy to a paired device or transfer the build to the simulator. Once installed, open the face’s **Settings** option to change on-wrist settings.

## Project structure

- `source/` — Monkey C application and watch-face code.
- `resources/` — settings, strings, layouts, and drawables.
- `manifest.xml` — app metadata, targets, permissions, and languages.
- `monkey.jungle` — Connect IQ project and compiler configuration.
- [`doc/development.md`](doc/development.md) — development and build guidance.

Keep layouts resolution-independent by using runtime display dimensions. The vivoactive 6 has a 390×390 AMOLED display; simulator controls respond when the simulator window has focus, while the physical device is touch-operated.
