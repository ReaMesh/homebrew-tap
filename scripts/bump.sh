#!/usr/bin/env bash
# Point the ReaMesh cask at a published release and commit the change.
#
#   scripts/bump.sh            # latest release of ReaMesh/ReaMesh
#   scripts/bump.sh 1.4.0      # a specific version
#
# Reads the DMG's SHA-256 from the release asset digest (no download needed)
# and falls back to downloading the DMG when GitHub has no digest for it.
set -euo pipefail

repo="ReaMesh/ReaMesh"
cask="$(cd "$(dirname "$0")/.." && pwd)/Casks/reamesh.rb"

if [[ $# -ge 1 ]]; then
  version="${1#v}"
else
  version="$(gh release view -R "$repo" --json tagName --jq '.tagName')"
  version="${version#v}"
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

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")"
if [[ "$current" == "$version" ]] && grep -q "sha256 \"${sha}\"" "$cask"; then
  echo "Cask already at ${version}."
  exit 0
fi

sed -i '' \
  -e "s/^  version \".*\"$/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"${sha}\"/" \
  "$cask"

git -C "$(dirname "$cask")" add "$cask"
git -C "$(dirname "$cask")" commit -q -m "chore: bump reamesh to ${version}"
echo "Cask bumped ${current} -> ${version} (${sha})."
