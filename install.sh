#!/bin/sh
# Installs the latest flow, or updates it in place:
#   curl -fsSL https://raw.githubusercontent.com/NavidJalali/flow/main/install.sh | sh
#
# FLOW_INSTALL_DIR   where to put it (default: ~/.local/bin)
# FLOW_DOWNLOAD_URL  where to get it (default: the latest GitHub release)
set -eu

die() {
    echo "flow: $*" >&2
    exit 1
}

fetch() {
    curl -fsSL --proto '=https,file' --retry 3 -o "$2" "$1" || die "could not download $1"
}

main() {
    url=${FLOW_DOWNLOAD_URL:-https://github.com/NavidJalali/flow/releases/latest/download}
    dir=${FLOW_INSTALL_DIR:-${HOME:?}/.local/bin}

    case "$(uname -s) $(uname -m)" in
        "Darwin arm64") target=macos-arm64 ;;
        "Linux x86_64") target=linux-x86_64 ;;
        "Linux aarch64" | "Linux arm64") target=linux-arm64 ;;
        *) die "there is no build for $(uname -s) $(uname -m)" ;;
    esac
    command -v curl >/dev/null || die "curl is needed"

    mkdir -p "$dir" || die "cannot create $dir"
    # Beside the final place, so that the last step is a rename: flow is always
    # either the old one or the new one, even while it is running.
    tmp=$(mktemp -d "$dir/.flow-install.XXXXXX") || die "cannot write to $dir"
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM

    archive=flow-$target.tar.gz
    fetch "$url/$archive" "$tmp/$archive"
    fetch "$url/SHA256SUMS.txt" "$tmp/SHA256SUMS.txt"

    want=$(awk -v name="$archive" '$2 == name { print $1 }' "$tmp/SHA256SUMS.txt")
    if command -v sha256sum >/dev/null; then
        got=$(sha256sum "$tmp/$archive")
    else
        got=$(shasum -a 256 "$tmp/$archive")
    fi
    [ -n "$want" ] && [ "$want" = "${got%% *}" ] || die "$archive does not match its checksum"

    tar -xzf "$tmp/$archive" -C "$tmp" flow
    version=$("$tmp/flow" --version) || die "the new version does not run on this machine; nothing was changed"
    mv -f "$tmp/flow" "$dir/flow"
    echo "$version is installed in $dir"

    case ":$PATH:" in
        *":$dir:"*) ;;
        *) echo "Add it to your PATH: export PATH=\"$dir:\$PATH\"" ;;
    esac
    command -v kubectl >/dev/null || echo "flow needs kubectl, which is not on your PATH."
}

# Last, so that a download cut short runs nothing.
main
