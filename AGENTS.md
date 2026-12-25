# AGENTS.md

Guidance for AI agents (and humans) working on this repository.

## AI
plan before executing; batch edits
never git commit or git push

## Project

Garmin Connect IQ **watch face** for vivoactive 6, written in **Monkey C** (.mc files, Monkey Java-like syntax). Entry chain: `App.getInitialView()` → `WatchFace` subclass in `source/MCWF27AView.mc`.

## Local SDK docs

- Full Connect IQ 9.3.1 docs in `../sdk-docs/` (refreshed from the official SDK zip; PDFs no longer published). Topic guides: `../sdk-docs/docs/Core_Topics/` (e.g. `Input_Handling.html`, `Properties_and_App_Settings.html`); API reference at `../sdk-docs/index.html`. Sample apps: `../sdk-samples/`. Both outside the project root because monkeyc compiles every `.mc` under the project tree.

## Commands

- Build/run: VS Code **Connect IQ** extension (F5 → simulator). No package manager; no unit tests configured.
- CLI equivalent: `monkeyc -w -y <key> -f monkey.jungle -o out.prg -d vivoactive6`, then `monkeydo out.prg vivoactive6`.
- Validate changes by building; check compile errors before claiming success. If the SDK/key isn't available in the environment, say so instead of pretending it built.

## Conventions

- One class per file in `source/`, filenames prefixed `MCWF27A` (keep the existing naming pattern for new files).
- UI geometry: use `dc.getWidth()/getHeight()` (or `Gfx` constants) rather than hardcoding pixels; device targets have different resolutions.
- Strings visible to users go in `resources/strings/` (`@Strings.Xxx`), settings/properties in `resources/settings/` (`Application.Properties.getValue(...)`), images/fonts in `resources/drawables/`.
- Don't hand-edit `manifest.xml` except for trivial attribute tweaks; prefer the VS Code "Monkey C: Edit Application/Permissions/Languages" commands.
- Keep `minApiLevel` compatibility in mind (currently 6.0.0); guard newer APIs with `has(:ModuleName)` checks where needed.
- Copyright/comments style: plain Monkey C comments (`//`), Javadoc-style for public functions like the template does.

## Watch-face specific constraints (important)

- **Battery**: `onUpdate` runs on every minute tick even in sleep mode. Keep drawing cheap: cache layouts, avoid per-frame allocations, use partial refresh where possible.
- `onEnterSleep`/`onExitSleep`: switch to a dimmed/simplified render in sleep; restore full detail in `onExitSleep`.
- Data sources (HR, steps, battery, temperature): read via `Toybox.Sensor`, `Toybox.ActivityMonitor`, `Toybox.System.getSystemStats()`; some require permissions in `manifest.xml` — add via the Edit Permissions tool, and declare required permissions in the PR description.
- Memory limits are tight (< ~130 KB heap on many devices): don't load large bitmaps per frame; reuse objects across updates.
- Obfuscation/time API quirks: use `System.getClockTime()` + `Lang.format`; handle 12/24 h via `System.getDeviceSettings().is24Hour` (already done in the view — keep it).

## Definition of done

- Builds cleanly for both `vivoactive6` targets (no warnings you introduced).
- Renders correctly in the simulator at both wake and sleep states.
- New user-facing strings/settings localized at least in `eng`.
- README updated if behavior/build steps changed.
