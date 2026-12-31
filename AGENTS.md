# AGENTS.md

Guidance for AI agents and contributors working on this repository.  
Never git commit or git push

## Project

Garmin Connect IQ watch face for vivoactive 6, written in Monkey C. The entry point is `App.getInitialView()` and the watch-face implementation is in `source/MCWF27AView.mc`.

## Repository conventions

- Plan before executing and batch related edits. 
- Keep one class per file under `source/`; follow the existing `MCWF27A` filename prefix.
- Use `dc.getWidth()`/`dc.getHeight()` or graphics constants for geometry; don't assume a fixed display size.
- Put user-visible strings in `resources/strings/`, settings and properties in `resources/settings/`, and images/fonts in `resources/drawables/`.
- Prefer the Connect IQ tooling for manifest edits; hand-edit only trivial attribute changes.
- Maintain the `minApiLevel` compatibility declared in the manifest and guard newer APIs when needed.
- Follow the existing Monkey C comment style (`//`) and public-function documentation style.

## Watch-face constraints

- Keep drawing efficient: updates occur on minute ticks, including in sleep mode; cache layouts and avoid per-frame allocations.
- Use a dimmed or simplified render in sleep and restore the full render on wake.
- Reuse objects and avoid loading large bitmaps during updates; watch memory is limited.
- Read device metrics through the relevant Connect IQ APIs and add required manifest permissions through the Connect IQ tooling.
- Preserve the existing 12/24-hour handling through `System.getDeviceSettings().is24Hour`.

## Validation and development

- Build both `vivoactive6` targets and check compiler output; exercise awake and sleep rendering in the simulator when applicable.
- There is no package manager. Unit tests live in `source/MCWF27ATests.mc` (Toybox.Test, run via `monkeyc -t` + `monkeydo <prg> <device> /t`; see `doc/development.md`). Keep test functions self-contained: helper methods are not emitted in unit-test builds. If the SDK or signing key is unavailable, report that rather than claiming a build passed.
- Keep new user-facing strings localized at least in English; update the README's app overview for significant user-visible changes and the [development guide](doc/development.md) for development/build changes.
- See the [README](README.md) for a brief app overview and the [development guide](doc/development.md) for SDK setup, builds, tests, and device installation.
- Do not commit machine-specific SDK or Java paths, or developer keys.
