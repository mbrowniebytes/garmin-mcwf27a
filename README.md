# MCWF27A

A custom watch face for the **Garmin vivoactive 6**, written in [Monkey C](https://developer.garmin.com/connect-iq/monkey-c/) using the Connect IQ SDK.


## Current state

- Multi-layout watch face (`source/MCWF27AView.mc`), drawn entirely in code (resolution independent, no layout XML).
- **Three layouts**, selectable via the "Layout" setting in Garmin Connect:
  1. **Two Columns** – large time and date above two curved columns of larger metric bars: steps, heart rate, stress, respiration, body battery, and battery.
  2. **Circular Gauges** – large centered time/day, with orbiting arcs for steps, battery, heart rate, stress, body battery, and respiration.
  3. **Digital Hybrid** – split digital time inside a minute-tick ring, with compact icon/value widgets around the dial.
- Metrics: time (12/24 h), day name/number, steps (vs. goal), heart rate, battery, stress, respiration, and body battery.
- Dimmed low-power render (`System.getDisplayMode()`); sleep mode shows only hour/minute/day.
- Layout, primary, data, hour, minute, date, and day colors can be changed from the watch-face settings screen.
- Data access isolated in `MCWF27AEngine` (cached once per update); drawing helpers in `MCWF27AStat`.
- Colors configurable via Connect IQ settings; body battery needs `SensorHistory`, compass heading needs `Positioning`, and the watchface uses `ComplicationSubscriber` for hold-to-launch actions. These permissions are declared in the manifest.

## Requirements

- [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) (with supported devices downloaded via the SDK Manager)
- [VS Code](https://code.visualstudio.com/) with the **Connect IQ** extension (recommended), or the `monkeyc` / `monkeydo` CLI tools
- A vivoactive 6 device (physical or [simulator](https://developer.garmin.com/connect-iq/developer-tools/))

## Project layout

```
manifest.xml          App metadata: id, type, targets, permissions, languages
monkey.jungle         Build configuration (SDK paths, per-device resource overrides)
source/               Monkey C source
  *App.mc             App entry point (getInitialView)
  *View.mc            WatchFace class: onLayout/onUpdate/onEnterSleep...
  *Background.mc      Background service (part of template; unused so far)
resources/
  drawables/          Images, fonts, launcher icon
  layouts/            Drawable layouts (WatchFace layout with TimeLabel)
  settings/           Properties/Settings XML (color, 24h format, icon/text labels)
  strings/            Localized strings
bin/                  Build output
../sdk-docs/           Local copy of the Connect IQ 9.3.1 docs (samples in ../sdk-samples)
```

Note: keep any `.mc` files you don't want compiled **outside the project root** — monkeyc sweeps the whole tree. Sample apps and the docs copy live in `../sdk-samples/` and `../sdk-docs/` for that reason.

Simulator note: emulator buttons only respond when the simulator window has focus (click inside it first); keyboard: arrows = UP/DOWN, Enter = START, Esc = BACK, L = LIGHT. Vivoactive6 is a touch-only device on hardware.

## Build & run

From VS Code (Connect IQ extension):

- **Build**: `Monkey C: Build for Device` (or Run/F5, which builds + launches the simulator)
- **Run in simulator**: `Monkey C: Run Product` → pick `vivoactive6`
- **Lint/verify**: `Monkey C: Verify Source` / build output shows errors

From the CLI:

```sh
# build (adjust path to your SDK bin and developer key)
monkeyc -w -y <PATH_TO_developer_key_key> -z manifest.xml \
  -f monkey.jungle -o bin/vivoactive6.prg -d vivoactive6

# run in simulator
monkeydo bin/vivoactive6.prg vivoactive6
```

A personal **developer key** (`developer_key.der`) is required to build; put its path in `monkey.jungle` (`base.sdkPath` / project settings) or pass `-y`.

The output `.prg` is what gets sideloaded to the watch (see below).

## Installing on the watch

No app store submission or Garmin Express is needed for sideloading your own build.

**USB sideload (simplest)**

1. Build for the watch model (`-d vivoactive6`) — the output `.prg` is what you install.
2. Connect the watch with the USB **data** cable (not a charge-only one); it mounts as a drive.
3. Copy the `.prg` to `GARMIN\APPS\GARMINMCWF27A.PRG` on the watch (file name = app `id` from `manifest.xml`).
4. Safely eject the drive. The watch shows **Verifying Connect IQ Apps**; pick the face under **Watch Face → Connect IQ**.
   - The `.prg` must be signed with the same developer key the watch was set up with (`-y`); otherwise it is rejected with an invalid-signature error.
   - Updating: delete the old `GARMINMCWF27A.PRG` on the watch and copy the new one.
   - Settings (color, icons, 24 h, layout) are changed on the watch itself under **Settings → Apps → Garmin MCWF27A**, not in Garmin Connect.

**Wireless developer deploy**

```sh
monkeydo out.prg vivoactive6
```

Pushes the `.prg` over Bluetooth when the watch is paired with the machine's phone/companion and in developer mode with your developer key installed.

**VS Code / emulator**

- `Monkey C: Build for Device` → the extension can deploy to a paired device or transfer to the simulator (`File → Transfer to Device` in the simulator).

Published via Connect IQ Store (`monkeyc` package → developer dashboard → review), or copy the `.prg` to your watch `GARMIN\APPS`



## Notes

- vivoactive 6 screen: AMOLED, 390×390 (check `dc.getWidth()/getHeight()` at runtime; keep layout resolution-independent).
- Respect low-power mode: heavy redraws belong in `onUpdate` while awake; sleep updates should be minimal (minute-tick only).
