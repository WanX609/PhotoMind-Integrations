#!/bin/sh
# Call only after obtaining consent. No network activity during discovery.
set -eu
umask 077
skill=$(CDPATH='' cd "$(dirname "$0")" && pwd -P)
case "${1:-}" in
    --install) if sh "$skill/discover.sh" 2>/dev/null; then exit 0; fi ;;
    --update) ;;
    *) echo 'Explicit consent required for --install or --update.' >&2; exit 2 ;;
esac
[ -z "${PHOTOMIND_CLI:-}" ] || { echo 'Check explicit PHOTOMIND_CLI first.' >&2; exit 1; }
case "${HOME:-}" in /*) ;; *) exit 1 ;; esac
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) target=linux-x86_64 ;;
    Darwin-arm64) target=macos-arm64 ;;
    Darwin-x86_64) target=macos-x86_64 ;;
    *) echo 'No compatible Headless asset.' >&2; exit 1 ;;
esac
tag=$(tr -d '\r\n' < "$skill/headless.version")
asset=photomind-$target.tar.gz
url=https://github.com/WanX609/PhotoMind/releases/download/$tag/$asset
base=$HOME/.photomind/headless
mkdir -p "$base"
tmp=$(mktemp -d "$base/engine.XXXXXXXXXX")
trap 'if [ -n "$tmp" ]; then rm -rf "$tmp"; fi' EXIT
trap 'exit 1' INT TERM HUP
download() {
    curl -q -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 15 \
        --max-time 600 --retry 2 -o "$tmp/$1" "$url$2"
}
download checksum .sha256
download archive ''
if command -v sha256sum >/dev/null; then
    result=$(sha256sum < "$tmp/archive")
else
    result=$(shasum -a 256 < "$tmp/archive")
fi
[ "$(cat "$tmp/checksum")" = "${result%% *}  $asset" ] || { echo 'SHA256 mismatch' >&2; exit 1; }
tar -xzf "$tmp/archive" -C "$tmp"
rm "$tmp/archive" "$tmp/checksum"
PHOTOMIND_CLI="$tmp/impasto" sh "$skill/discover.sh" >/dev/null
"$tmp/impasto" reference stroke >/dev/null
printf '%s\n' "${tmp##*/}" > "$tmp/pointer"
# A signal after this point may leave an unused bundle, never a broken pointer.
candidate=$tmp
tmp=
mv -f "$candidate/pointer" "$base/active"
printf '%s\n' "$candidate/impasto"
