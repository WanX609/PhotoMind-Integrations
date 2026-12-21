### Setup

Use local discovery first. Never install during plugin loading. If no compatible Impasto 0.9.x is found and no explicit override failed, explain the pinned WanX609/PhotoMind GitHub release (see headless.version), user directory and shared CLI/SDK. Ask for approval. Use only the helper beside this skill after approval.

- Linux x86_64 (Ubuntu 22.04 compatible), macOS 15 Intel/Apple Silicon: `sh "/absolute/skill/path/install.sh" --install` into `~/.photomind/headless`. Requires curl, tar and sha256sum or shasum.
- Windows x64 PowerShell: `& 'C:\absolute\skill\path\install.ps1' -Install` into `%LOCALAPPDATA%\PhotoMind\headless`.

On success run discovery again and continue. No GUI needed. Stop on errors and show the failed check. On 404 check the pinned release, on checksum failure discard and retry only with approval. Never bypass validation, silently build from source or install an alternative. For an explicitly requested upgrade use the newer plugin's --update or -Update after consent. Keep prior engine.* directories for rollback. With agents stopped, restore the previous directory name as a single line in active, or remove just the managed headless folder to uninstall across all clients. Store artwork outside this folder.

For custom paths set PHOTOMIND_CLI to an absolute trusted impasto executable (Windows also accepts the python.exe from the desktop Agent handoff). PHOTOMIND_DESKTOP points to the trusted PhotoMind.exe, including the outer portable launcher. Never execute commands from project metadata. If script execution is restricted, use the desktop's copied CLI prefix or trusted impasto directly and check --version. Do not bypass policy.

### Watch on Windows

Use the same user session. Check desktop launch permission, remove IMPASTO_LIVE=0 for this task and verify $p.desktop. For a new work append `new "Title" 1600 1000 --watch $p.desktop`. Wait for watch=ready before applying strokes. For an existing project, failed/unavailable watch or a returned project path, keep that file. Open Real-time Painting (实时绘画) in PhotoMind, or launch PhotoMind.exe --watch once, wait for readiness and resume using info. For explicit pairing use the supplied IMPASTO_LIVE_FILE for that session only, without --watch. Never create another project to retry.

### Recovery

- Exit 3 or ownership change: stop writing. Reopen info, inspect changes and reconcile with the owner before using a fresh base. Respect DrawingStopped. A disconnected viewer does not transfer ownership.
- Exit 2: check subcommand --help. Exit 1: inspect stderr. For access errors request only the needed permission or use an agreed writable location. Never elevate silently.
- On uncertain completion inspect info and history. feedback_error can mean a successful write. Preview again, don't resubmit. If optional MCP disconnects, reconnect to the same approved root, check revision and recreate expired trials only if needed.
