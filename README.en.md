# PhotoMind Integrations

**Why ask an agent that doesn’t need a mouse to use software built around one?**

So I built PhotoMind, the most agent-native Photoshop. It lets an LLM paint one stroke at a time, with very little back-and-forth.

[中文](README.md) · [Development and verification](docs/development.md) · [Marketplace guide](docs/markets.md)

Ask Codex, Claude Code or DeepSeek Harness (DSH) to paint with [PhotoMind](https://github.com/WanX609/PhotoMind), revise editable strokes, watch a new painting on Windows or export a layered PSD. Each client gets a small on-demand skill and local discovery scripts. No desktop collaboration or shortcut plugin is required. Version 0.2.1 shares one engine across clients. A fresh install uses Impasto 0.9.1 from [PhotoMind 0.19.0](https://github.com/WanX609/PhotoMind/releases/tag/v0.19.0). Existing compatible engines stay in place. Install from GitHub or [download packages and checksums](https://github.com/WanX609/PhotoMind-Integrations/releases/latest).

## Before installing

Install the plugin and ask “Paint an oil landscape”. Name PhotoMind explicitly if needed. Reuse local Impasto 0.9.x or approve a verified Headless download from PhotoMind GitHub Releases to continue painting. No Python setup or compilation. Targets Windows x64, macOS 15 Intel/Apple Silicon and Ubuntu 22.04 compatible x64. See [updates and removal](shared/help.md). The Windows desktop app is optional for live viewing. Video needs FFmpeg. Grant shell and artwork folder access on the same machine. A cloud agent cannot see a separate PC's viewer. Trust the executable search path and consider which file paths, images and command results your agent sends to its model provider.

## Choose your client

GitHub commands target the default branch. Start a fresh session after changes. Uninstalling a plugin leaves projects intact.

### Codex

```sh
codex plugin marketplace add WanX609/PhotoMind-Integrations
codex plugin add photomind@photomind-tools
```

For local installation replace the repository name with its absolute checkout path. Update Git sources with `codex plugin marketplace upgrade photomind-tools`, then remove and add the plugin again. Uninstall with `codex plugin remove photomind@photomind-tools`. Optionally remove the source with `codex plugin marketplace remove photomind-tools`.

### Claude Code

Inside a recent Claude Code session run:

```text
/plugin install photomind --marketplace WanX609/PhotoMind-Integrations
```

For local installation run `claude plugin marketplace add .` from the checkout root followed by `claude plugin install photomind@photomind-tools`. Update with `claude plugin marketplace update photomind-tools` then `claude plugin update photomind@photomind-tools`. Uninstall with `claude plugin uninstall photomind@photomind-tools`. Optionally run `claude plugin marketplace remove photomind-tools`.

### DeepSeek Harness

Use a DSH 0.3 profile with the skills service (tested on 0.3.0-rc.4). [Download the DSH tarball](https://github.com/WanX609/PhotoMind-Integrations/releases/latest) and open a terminal in its folder, or run `python tools/package.py --platform dsh` and enter dist. Keep the tarball for reinstalls. Substitute your profile for paint.

```sh
dsh plugin --profile paint add ./dsh-plugin-photomind-0.2.1.tgz
dsh --profile paint --dump-config
dsh --profile paint
```

Look for dsh-plugin-photomind in the configuration. Repeat add with a newer tarball to update and restart that profile. Uninstall with `dsh plugin --profile paint remove dsh-plugin-photomind`.

## Use

- “Paint a moonlit harbor in PhotoMind, headless. Save a layered project in this folder and export PNG.”
- “Start a live painting in PhotoMind and wait for the viewer before drawing.”
- “Reopen harbor.photomind, try warmer lights, and show me the difference before committing.” Legacy .impasto projects are supported.

Windows discovery checks common install folders and PATH. POSIX shells search for impasto. For portable installs set `$env:PHOTOMIND_DESKTOP='D:\PhotoMind\PhotoMind.exe'`. To override the CLI set `$env:PHOTOMIND_CLI='D:\Tools\Scripts\impasto.exe'` or `export PHOTOMIND_CLI='/opt/paint/bin/impasto'` before starting the client. Windows also accepts the python.exe from PhotoMind's Agent handoff. Use absolute trusted executable paths without arguments. Close the shell to clear temporary settings.

If watching fails, keep the saved project and retry the viewer. On conflicts, check the current revision and ownership before editing. See [recovery](shared/help.md). Optional stdio MCP uses the upstream engine with an explicit artwork root. No automatic server, hooks or downloads.

Tested on Linux with local plugin installs, headless edits, stale revision rejection, PNG, PSD, MP4 and MCP. Windows tests covered Codex installation from GitHub, portable discovery, live painting and handoff. Claude Code loading was simulated on Windows. Fresh installer discovery and model-driven sessions remain unverified. [MIT](LICENSE) covers this repository. The engine is distributed separately under [PhotoMind's license](https://github.com/WanX609/PhotoMind/blob/main/LICENSING.md).
