#!/bin/sh
# Dev Container Feature: install the gridpin command from the release archive of the project.
# Static (musl) build: runs on Debian, Ubuntu and Alpine alike. The archive is checked against SHA256SUMS of the same release.
set -eu

VERSION="${VERSION:-latest}"
COUNTRIES="${COUNTRIES:-}"
REPO="${GRIDPIN_RELEASES_URL:-https://github.com/gridpin/gridpin/releases}"  # overridable for tests only

need() { command -v "$1" >/dev/null 2>&1; }

if ! need curl || ! need tar || ! need sha256sum; then
  if need apt-get; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y && apt-get install -y --no-install-recommends curl ca-certificates tar coreutils
  elif need apk; then
    apk add --no-cache bash curl ca-certificates tar coreutils
  else
    echo "gridpin Feature: curl, tar and sha256sum are needed and no known package manager is here." >&2
    exit 1
  fi
fi

case "$(uname -m)" in
  x86_64 | amd64) ARCH=x86_64 ;;
  aarch64 | arm64) ARCH=aarch64 ;;
  *) echo "gridpin Feature: no build for $(uname -m)." >&2; exit 1 ;;
esac
ARCHIVE="gridpin-${ARCH}-unknown-linux-musl.tar.gz"

if [ "$VERSION" = "latest" ]; then BASE="$REPO/latest/download"; else BASE="$REPO/download/v${VERSION#v}"; fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$BASE/$ARCHIVE" -o "$TMP/$ARCHIVE"
curl -fsSL "$BASE/SHA256SUMS" -o "$TMP/SHA256SUMS"
WANT="$(grep "  $ARCHIVE\$" "$TMP/SHA256SUMS" | cut -d' ' -f1)"
GOT="$(sha256sum "$TMP/$ARCHIVE" | cut -d' ' -f1)"
if [ -z "$WANT" ] || [ "$WANT" != "$GOT" ]; then
  echo "gridpin Feature: checksum of $ARCHIVE does not match SHA256SUMS of the release; nothing installed." >&2
  exit 1
fi
tar -xzf "$TMP/$ARCHIVE" -C "$TMP"
install -m 0755 "$TMP/gridpin" /usr/local/bin/gridpin
gridpin --version

if [ -n "$COUNTRIES" ]; then
  # sheets are kept in the home of the user who builds; remote user files are fetched at build time as root
  OLDIFS="$IFS"; IFS=','
  for cc in $COUNTRIES; do
    IFS="$OLDIFS"
    cc="$(echo "$cc" | tr -d ' ')"
    [ -n "$cc" ] && GRIDPIN_HOME="${GRIDPIN_HOME:-/usr/local/share/gridpin}" gridpin sheets fetch "$cc"
  done
  IFS="$OLDIFS"
fi
