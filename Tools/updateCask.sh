#!/usr/bin/env bash
#
# Updates Casks/trackaudio.rb to the latest TrackAudio release.
# Works locally (macOS/Linux) and in GitHub Actions.
# Requires: curl, jq, perl, shasum or sha256sum.

set -euo pipefail

REPO="pierr3/TrackAudio"
CASK="$(cd "$(dirname "$0")/.." && pwd)/Casks/trackaudio.rb"
ARCHES=("apple-silicon" "x64")

output() {
    echo "$1=$2"
    if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
        echo "$1=$2" >> "$GITHUB_OUTPUT"
    fi
}

sha256() {
    if command -v sha256sum > /dev/null; then
        sha256sum "$1" | cut -d ' ' -f 1
    else
        shasum -a 256 "$1" | cut -d ' ' -f 1
    fi
}

headers=(-H "Accept: application/vnd.github+json")
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    headers+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

release=$(curl -fsSL "${headers[@]}" \
    "https://api.github.com/repos/${REPO}/releases/latest")

version=$(jq -r '.tag_name' <<< "$release")
current=$(sed -nE 's/^ *version "([^"]+)".*/\1/p' "$CASK")

if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
    echo "Unexpected release tag '${version}', aborting" >&2
    exit 1
fi

echo "Current: ${current}, latest: ${version}"

if [[ "$version" == "$current" ]]; then
    output updated false
    exit 0
fi

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

prefix=""
sha_arm=""
sha_intel=""

for arch in "${ARCHES[@]}"; do
    # Match case-insensitively, upstream has changed the capitalization before
    name=$(jq -r --arg file "trackaudio-${version}-${arch}.dmg" \
        '.assets[] | select((.name | ascii_downcase) == $file) | .name' <<< "$release")

    if [[ -z "$name" || $(wc -l <<< "$name") -ne 1 ]]; then
        echo "No unique ${arch} DMG found in release ${version}, aborting" >&2
        exit 1
    fi

    arch_prefix="${name%-"${version}"-"${arch}".dmg}"
    if [[ -n "$prefix" && "$prefix" != "$arch_prefix" ]]; then
        echo "Asset names differ between architectures, aborting" >&2
        exit 1
    fi
    prefix="$arch_prefix"

    echo "Downloading ${name}"
    curl -fsSL -o "${workdir}/${name}" \
        "https://github.com/${REPO}/releases/download/${version}/${name}"

    hash=$(sha256 "${workdir}/${name}")
    echo "${arch}: ${hash}"
    case "$arch" in
        apple-silicon) sha_arm="$hash" ;;
        x64) sha_intel="$hash" ;;
    esac
done

VERSION="$version" PREFIX="$prefix" \
SHA_ARM="$sha_arm" SHA_INTEL="$sha_intel" \
perl -pi -e '
    s/^(\s*version ")[^"]+/$1$ENV{VERSION}/;
    s/(\barm:\s*")[0-9a-f]{64}/$1$ENV{SHA_ARM}/;
    s/(\bintel:\s*")[0-9a-f]{64}/$1$ENV{SHA_INTEL}/;
    s{(/download/#\{version\}/)[^/"]+(-#\{version\}-#\{arch\}\.dmg)}{$1$ENV{PREFIX}$2};
' "$CASK"

for expected in "version \"${version}\"" "arm:   \"${sha_arm}\"" "intel: \"${sha_intel}\"" \
    "/${prefix}-#{version}-#{arch}.dmg"; do
    if ! grep -qF "$expected" "$CASK"; then
        echo "Cask was not updated as expected (missing: ${expected}), aborting" >&2
        exit 1
    fi
done

output updated true
output version "$version"
