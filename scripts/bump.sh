#!/usr/bin/env bash
# Point the ReaMesh cask at a published release and commit the change.
#
#   scripts/bump.sh            # latest release of ReaMesh/ReaMesh
#   scripts/bump.sh 1.4.0      # a specific version
#
# Reads the DMG's SHA-256 from the release asset digest (no download needed)
# and falls back to downloading the DMG when GitHub has no digest for it.
# Exits 0 without a commit when the cask is already current. Prints
# `bumped=<version>` on the last line after a bump, for the workflow.
# Runs on macOS and Linux.
set -euo pipefail

repo="ReaMesh/ReaMesh"
root="$(cd "$(dirname "$0")/.." && pwd)"
cask="$root/Casks/reamesh.rb"

if [[ $# -ge 1 ]]; then
  version="${1#v}"
else
  # `gh release view` without a tag is the latest release that is neither a
  # draft nor a pre-release, so Beta-only releases never reach the cask.
  version="$(gh release view -R "$repo" --json tagName --jq '.tagName')"
  version="${version#v}"
fi

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Not a version: $version" >&2
  exit 1
fi

dmg="ReaMesh_${version}.dmg"
digest="$(gh release view "v${version}" -R "$repo" --json assets \
  --jq ".assets[] | select(.name == \"${dmg}\") | .digest")"

if [[ -z "$digest" || "$digest" == "null" ]]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  gh release download "v${version}" -R "$repo" -p "$dmg" -D "$tmp"
  sha="$(shasum -a 256 "$tmp/$dmg" | cut -d' ' -f1)"
else
  sha="${digest#sha256:}"
fi

if [[ ! "$sha" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Not a SHA-256: $sha" >&2
  exit 1
fi

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")"
if [[ "$current" == "$version" ]] && grep -q "sha256 \"${sha}\"" "$cask"; then
  echo "Cask already at ${version}."
  exit 0
fi

# Write through a temp file: `sed -i` takes different arguments on macOS and Linux.
sed -e "s/^  version \".*\"$/  version \"${version}\"/" \
    -e "s/^  sha256 \".*\"$/  sha256 \"${sha}\"/" \
    "$cask" > "$cask.tmp"
mv "$cask.tmp" "$cask"

git -C "$root" add "$cask"
git -C "$root" commit -q -m "chore: bump reamesh to ${version}"
echo "Cask bumped ${current} -> ${version} (${sha})."
echo "bumped=${version}"
