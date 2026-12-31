# MCWF27A

_**app is not under active development**_

A custom Garmin vivoactive 6 watch face written in [Monkey C](https://developer.garmin.com/connect-iq/monkey-c/) with the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/).

## Features

- Two native styles: Curved Two Columns and Digital Hybrid with split digital time and a minute ring.
- Curved Two Columns places Steps, Heart Rate, and Stress in the left column, with the date, Respiration Rate, and Battery in the right column; rows follow the round display's curve. A compass needle and compact direction/degree readout share one centered line above the lower bezel edge.
- Digital Hybrid shows a compass needle and heading degrees. An unavailable heading displays `--°` in either style.
- Independent Hour, Minute, Date, and Weekday color controls, plus Garmin-native Accent Color and Data Color controls.
- Simplified, dimmed display in low-power sleep mode.

## Settings

Select MCWF27A in the watch’s face picker and swipe left to open its Garmin settings. Data widgets are fixed and are not selectable in settings: Curved Two Columns places Steps, Heart Rate, and Stress down the left side, with the date, Respiration Rate, and Battery down the right side; its compass needle and compact direction/degree readout share one centered line above the lower bezel edge. Digital Hybrid shows Steps, Heart Rate, Battery, Stress, Body Battery, and Respiration Rate around its dial. An unavailable heading displays `--°` in either style. **Accent Color** sets global accents such as the minute-ring marks, while **Data Color** colors metric icons and readings. **Hour Color**, **Minute Color**, **Date Color**, and **Weekday Color** independently select from the face’s named palette (Dark Gray, Light Gray, Soft Gray, Blue, Red, White, Sky Blue, Soft Green, Soft Orange, and Soft Purple). The Garmin **Style** setting switches between Curved Two Columns and Digital Hybrid. Return to the face picker and choose **Apply** to activate the watch face.

## Development

Use the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the supported device definitions, and optionally [VS Code](https://code.visualstudio.com/) with the Connect IQ extension. In VS Code, use **Monkey C: Build for Device** to build or **Monkey C: Run Product** to launch the simulator for `vivoactive6`. See the [development guide](doc/development.md) for platform-neutral build and validation guidance.

## Install on the watch

For USB sideloading, build a fresh `.prg` for the physical `vivoactive6` target, connect the watch using a USB data cable, and copy the build to `GARMIN\APPS\GARMINMCWF27A.PRG` on the watch. Safely eject the drive; after verification, find the face under **Watch Face → Connect IQ**. To update it, replace the existing file with the new build.

The app must be signed with the developer key registered on the watch; keep developer keys private and out of version control. The Connect IQ extension can also deploy to a paired device or transfer the build to the simulator. Once installed, open the face’s Garmin settings to change its style or colors.

## Project structure

- `source/` — Monkey C application and watch-face code.
- `resources/` — settings, strings, layouts, and drawables.
- `manifest.xml` — app metadata, targets, permissions, and languages.
- `monkey.jungle` — Connect IQ project and compiler configuration.
- [`doc/development.md`](doc/development.md) — development and build guidance.

Keep layouts resolution-independent by using runtime display dimensions. The vivoactive 6 has a 390×390 AMOLED display; simulator controls respond when the simulator window has focus, while the physical device is touch-operated.
