# Development

## Tooling

Install Connect IQ SDK 9.3.1 and the `vivoactive6` device definitions from the [Connect IQ SDK page](https://developer.garmin.com/connect-iq/sdk/). The commands below use Windows PowerShell from the repository root. Add the SDK `bin` directory to `PATH` so `connectiq`, `monkeyc`, and `monkeydo` are available; see Garmin's [command-line setup](https://developer.garmin.com/connect-iq/reference-guides/monkey-c-command-line-setup/) and [compiler options](https://developer.garmin.com/connect-iq/articles/monkey-c/Compiler_Options.html). [VS Code](https://code.visualstudio.com/) and its Connect IQ extension are optional.

## Project layout

- `source/` — Monkey C application and watch-face code; `MCWF27AView.mc` implements the watch face.
- `resources/` — settings, strings, layouts, and drawables.
- `manifest.xml` — app metadata, targets, permissions, and languages.
- `monkey.jungle` — Connect IQ project and compiler configuration.

## Build and validate

- Start the simulator in a separate PowerShell window and leave it open while running `monkeydo`:

```powershell
$sdkBin = 'C:\path\to\connectiq-sdk-9.3.1\bin'
$env:PATH = "$sdkBin;$env:PATH"
connectiq
```

From a second PowerShell window at the repository root, set the SDK and developer-key paths, then build and run the test PRG:

```powershell
$sdkBin = 'C:\path\to\connectiq-sdk-9.3.1\bin'
$developerKey = 'C:\path\to\developer_key.der'
$env:PATH = "$sdkBin;$env:PATH"

# Optional normal build for the vivoactive6 target.
monkeyc -f monkey.jungle -o bin\mcwf27a-vivoactive6.prg -p "$sdkBin\projectInfo.xml" -d vivoactive6 -y $developerKey

# Compile the self-contained Toybox.Test functions and run them in the simulator.
monkeyc -f monkey.jungle -o bin\mcwf27a-cli-tests.prg -p "$sdkBin\projectInfo.xml" -d vivoactive6 -y $developerKey -t
monkeydo bin\mcwf27a-cli-tests.prg vivoactive6 /t
```

Replace the example paths with your SDK and developer key locations; keep the key outside the repository. Review compiler output, then confirm the `RESULTS` summary reports passing tests. The `/t` run requires the simulator and is not headless. After `monkeydo` finishes, close the simulator with its normal window close control; do not terminate it while tests are running.

There is no package manager. Tests in `source/MCWF27ATests.mc` cover 12/24-hour formatting, compass labels and text, compact number formatting, and month lengths including leap-year rules. They do not test angle conversion or drawing output. Test functions are self-contained because shared helper methods are not emitted in unit-test builds.

### Simulator-only rendering checks

`Toybox.Test` cannot assert drawing output. In the simulator, check both face styles in awake and sleep modes and verify 12/24-hour formatting. For Digital Hybrid, inspect the minute-ring placement. Inspect `semiCircleGraph` on widgets at different face positions with zero, partial, and full values; confirm left/right orientation and fill direction remain unchanged.

`manifest.xml` retains `minApiLevel` 6.0.0: Garmin's [compatible-device list](https://developer.garmin.com/connect-iq/compatible-devices/) lists `vivoactive 6` at API level 6.0.

## Install on a vivoactive 6

Build a fresh `.prg` for the physical `vivoactive6` target using the normal build command above. Connect the watch with a USB data cable and copy the signed build to `GARMIN\APPS\GARMINMCWF27A.PRG`; safely eject the watch, then find the face under **Watch Face → Connect IQ**. To update it, replace the existing file with the new build. The app must be signed with a developer key accepted by the watch; see the signing guidance below. The Connect IQ extension can also deploy to a paired device or transfer a build to the simulator.

## Signing keys

Use a developer key authorized for the target watch. Keep signing keys private and outside version control; do not copy them into the project or include local key paths in tracked configuration. A sideloaded build must be signed with a key accepted by the watch.

Keep keys out of project root.  
`../keys/`

## Git configuration

Configure a GitHub noreply email and Windows line-ending behavior:

~[user dir]/.gitconfig
```text
[user]
    name = [your GitHub name]
    email = [your GitHub noreply email]
[core]
    autocrlf = input
```

## Contributions

Use code completion, documentation, AI code generation, AI chat, AI analysis,
AI agents, code quality tools, tests, or any other tools you find useful. Directly
review every AI-generated result. Use clear, maintainable names and avoid emoji
in code.

Follow existing patterns or improve them where appropriate.

Keep pull requests small and focused.

## AI context

Project-specific AI instructions and guidelines are located in:
- [../AGENTS.md](../AGENTS.md)


AI tools used in the project include:
Qwen, Junie, Copilot, Lumo
