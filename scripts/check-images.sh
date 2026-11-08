#!/usr/bin/env bash
# Verify that every image in scripts/images.txt has both linux/amd64 and linux/arm64.
# Uses only curl + grep (anonymous registry API). Works on macOS bash 3.2 and Linux.
# Usage: ./scripts/check-images.sh [image ...]
set -euo pipefail
cd "$(dirname "$0")/.."

ACCEPT='application/vnd.oci.image.index.v1+json,application/vnd.docker.distribution.manifest.list.v2+json,application/vnd.oci.image.manifest.v1+json,application/vnd.docker.distribution.manifest.v2+json'

split_ref() { # sets REG REPO TAG
  local ref="$1" first rest
  TAG="${ref##*:}"; ref="${ref%:*}"
  first="${ref%%/*}"
  if [[ "$ref" == */* && ( "$first" == *.* || "$first" == *:* ) ]]; then
    REG="$first"; REPO="${ref#*/}"
  else
    REG="registry-1.docker.io"; REPO="$ref"
    [[ "$REPO" == */* ]] || REPO="library/$REPO"
  fi
}

fetch_manifest() {
  local url="https://$REG/v2/$REPO/manifests/$TAG" hdr token realm service
  hdr=$(curl -sSIL -H "Accept: $ACCEPT" "$url" 2>/dev/null | grep -i '^www-authenticate:' | tail -1 || true)
  token=""
  if [[ -n "$hdr" ]]; then
    realm=$(echo "$hdr" | sed -E 's/.*realm="([^"]+)".*/\1/')
    service=$(echo "$hdr" | grep -o 'service="[^"]*"' | cut -d'"' -f2 || true)
    token=$(curl -fsSL "$realm?service=$service&scope=repository:$REPO:pull" | grep -oE '"(token|access_token)": ?"[^"]+"' | head -1 | sed -E 's/.*: ?"([^"]+)"/\1/')
  fi
  if [[ -n "$token" ]]; then
    curl -fsSL -H "Accept: $ACCEPT" -H "Authorization: Bearer $token" "$url"
  else
    curl -fsSL -H "Accept: $ACCEPT" "$url"
  fi
}

if [[ $# -gt 0 ]]; then images="$*"; else images=$(grep -vE '^\s*(#|$)' scripts/images.txt); fi
fail=0
for img in $images; do
  split_ref "$img"
  if ! m=$(fetch_manifest 2>/dev/null); then
    printf 'FAIL  %-58s manifest not found\n' "$img"; fail=1; continue
  fi
  m=$(echo "$m" | tr -d ' \n')
  amd=no; arm=no
  echo "$m" | grep -q '"architecture":"amd64","os":"linux"\|"os":"linux","architecture":"amd64"\|"architecture":"amd64"' && amd=yes
  echo "$m" | grep -q '"architecture":"arm64"' && arm=yes
  if [[ $amd == yes && $arm == yes ]]; then
    printf 'PASS  %-58s amd64+arm64\n' "$img"
  else
    printf 'FAIL  %-58s amd64=%s arm64=%s\n' "$img" "$amd" "$arm"; fail=1
  fi
done
exit $fail
