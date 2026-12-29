# Development

## Tooling

Install the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) and the device definitions you need. [VS Code](https://code.visualstudio.com/) with the Connect IQ extension provides project build, source verification, and simulator commands without requiring project-specific setup instructions here.

Check for local docs before doing http requests for sdk documentation.  
`../sdk-docs/`   
`../sdk-samples/`

## Build and validate

- In VS Code, use **Monkey C: Build for Device** to build, or **Monkey C: Run Product** to select a device and launch its simulator.
- For command-line workflows, use the SDK-provided `monkeyc` compiler and `monkeydo` simulator/deployment tools; consult the official Connect IQ documentation for options and platform-specific setup.
- Build for the intended physical device and simulator target, and review compiler output for errors before treating a build as successful.
- There is no package manager or configured unit-test suite. See the [README](../README.md) for watch installation and user settings.

## Signing keys

Use a developer key authorized for the target watch. Keep signing keys private and outside version control; do not copy them into the project or include local key paths in tracked configuration. A sideloaded build must be signed with a key accepted by the watch.

Keep keys out of project root.  
`../keys/`

AI tools used in the project include:
Qwen, Junie, Copilot, Lumo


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
Qwen, Junie, Lumo
