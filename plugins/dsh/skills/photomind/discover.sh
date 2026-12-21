#!/bin/sh
# Only the verified absolute path goes to stdout.
set -eu
status=1
probe() {
    case "$1" in /*) ;; *) return ;; esac
    if [ -f "$1" ] && [ -x "$1" ] && version=$("$1" --version); then
        patch=${version#"Impasto 0.9."}
        case "$patch" in ''|*[!0-9]*) status=2; return ;; esac
        [ "$version" != "$patch" ] || { status=2; return; }
        printf '%s\n' "$version" >&2
        printf '%s\n' "$1"
        exit 0
    fi
    return 0
}
if [ -n "${PHOTOMIND_CLI:-}" ]; then
    probe "$PHOTOMIND_CLI"
else
    if [ -n "${HOME:-}" ]; then
        base=$HOME/.photomind/headless
        if [ -f "$base/active" ] && read -r id < "$base/active"; then
            case "$id" in *[!a-zA-Z0-9.]*|*..*) ;; engine.?*) probe "$base/$id/impasto" ;; esac
        fi
        probe "$HOME/Applications/PhotoMind.app/Contents/Resources/bin/photomind"
        probe "$HOME/.local/bin/impasto"
    fi
    probe /Applications/PhotoMind.app/Contents/Resources/bin/photomind
    IFS=:
    set -f
    for dir in ${PATH:-} /opt/homebrew/bin /usr/local/bin; do
        case "$dir" in /*) ;; *) continue ;; esac
        [ "$(cd "$dir" 2>/dev/null && pwd -P)" != "$(pwd -P)" ] || continue
        probe "$dir/impasto"
    done
fi
echo 'Expected Impasto 0.9.x. Check PHOTOMIND_CLI or request a Headless installation.' >&2
exit "$status"
