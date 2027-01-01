#!/bin/sh
# Install a Sangscription release into ~/.local/bin (or $PREFIX/bin).
#   curl -fsSL https://raw.githubusercontent.com/phimage/Sangscription/main/install.sh | sh
# VERSION=v0.1.0 picks a release.
set -eu
repo=phimage/Sangscription
prefix=${PREFIX:-$HOME/.local}

case "$(uname -s) $(uname -m)" in
    "Darwin arm64") target=macos-arm64 ;;
    "Linux x86_64") target=linux-x86_64 ;;
    "Linux aarch64") target=linux-arm64 ;;
    *) echo "no prebuilt binary for $(uname -sm); build from source" >&2; exit 1 ;;
esac
archive=sangscription-$target.tar.gz

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fetch() { # asset name
    if [ -n "${VERSION:-}" ]; then url=https://github.com/$repo/releases/download/$VERSION/$1
    else url=https://github.com/$repo/releases/latest/download/$1; fi
    curl -fsSL --proto '=https' -o "$tmp/$1" "$url"
}

fetch "$archive"
fetch SHA256SUMS.txt
want=$(awk -v f="$archive" '$2 == f { print $1 }' "$tmp/SHA256SUMS.txt")
if command -v sha256sum >/dev/null 2>&1; then got=$(sha256sum "$tmp/$archive"); else got=$(shasum -a 256 "$tmp/$archive"); fi
[ -n "$want" ] && [ "${got%% *}" = "$want" ] || { echo "checksum mismatch for $archive" >&2; exit 1; }

tar -xzf "$tmp/$archive" -C "$tmp"
mkdir -p "$prefix/bin"
install -m 755 "$tmp/sangscription-$target/sangscription" "$prefix/bin/sangscription"
install -m 755 "$tmp/sangscription-$target/sangscription-models" "$prefix/bin/sangscription-models"

echo "installed to $prefix/bin"
case ":$PATH:" in *":$prefix/bin:"*) ;; *) echo "add it to your PATH: export PATH=\"$prefix/bin:\$PATH\"" ;; esac
command -v ffmpeg >/dev/null 2>&1 || echo "ffmpeg is required and was not found: install it with your package manager"
echo "next: sangscription   (the first start downloads the models, about 80 MB)"
