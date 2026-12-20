#!/bin/sh
# Print just the verified executable. Don't evaluate user-supplied command strings.
set -eu
if [ -n "${PHOTOMIND_CLI:-}" ]; then
    cli=$PHOTOMIND_CLI
else
    cli=
    old_ifs=$IFS
    IFS=:
    set -f
    for dir in ${PATH:-} "${HOME:-}/.local/bin" /opt/homebrew/bin /usr/local/bin; do
        case "$dir" in /*) ;; *) continue ;; esac
        [ "$(cd "$dir" 2>/dev/null && pwd -P)" != "$(pwd -P)" ] || continue
        if [ -x "$dir/impasto" ] && [ -f "$dir/impasto" ]; then
            cli=$dir/impasto
            break
        fi
    done
    IFS=$old_ifs
fi
case "$cli" in
    /*) ;;
    *) echo 'Install Impasto or set PHOTOMIND_CLI to its absolute path. See https://github.com/WanX609/PhotoMind/blob/main/docs/START.md' >&2; exit 1 ;;
esac
if ! version=$("$cli" --version); then
    echo 'Cannot start Impasto. Check executable permissions and installation.' >&2
    exit 1
fi
patch=${version#"Impasto 0.9."}
case "$patch" in
    ''|*[!0-9]*) echo 'Expected Impasto 0.9.x. Check PHOTOMIND_CLI or update the plugin/engine.' >&2; exit 2 ;;
esac
if [ "$patch" = "$version" ]; then
    echo 'Unexpected CLI identity. Check PHOTOMIND_CLI.' >&2
    exit 2
fi
printf '%s\n' "$version" >&2
printf '%s\n' "$cli"
