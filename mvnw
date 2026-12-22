#!/bin/sh
# Apache Maven Wrapper (only-script) launcher for POSIX shells
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PROPS="$SCRIPT_DIR/.mvn/wrapper/maven-wrapper.properties"

if [ ! -f "$PROPS" ]; then
  echo "ERROR: $PROPS not found." >&2
  exit 1
fi

DIST_URL="$(grep '^distributionUrl=' "$PROPS" | cut -d= -f2-)"
if [ -z "$DIST_URL" ]; then
  echo "ERROR: distributionUrl missing in $PROPS." >&2
  exit 1
fi

FILE="$(basename "$DIST_URL")"
DIST_NAME="$(printf '%s' "$FILE" | sed 's/-bin\.zip$//')"

if command -v sha256sum >/dev/null 2>&1; then
  HASH="$(printf '%s' "$DIST_URL" | sha256sum | cut -d' ' -f1)"
elif command -v shasum >/dev/null 2>&1; then
  HASH="$(printf '%s' "$DIST_URL" | shasum -a 256 | cut -d' ' -f1)"
else
  echo "ERROR: sha256sum or shasum is required." >&2
  exit 1
fi

DIST_DIR="$HOME/.m2/wrapper/dists/$DIST_NAME/$HASH"
MVN_BIN="$DIST_DIR/bin/mvn"

if [ ! -x "$MVN_BIN" ]; then
  echo "Downloading Maven from $DIST_URL..." >&2
  mkdir -p "$DIST_DIR"
  TMP_ZIP="$(mktemp)"
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_ZIP" "$TMP_DIR"' EXIT
  curl -fsSL "$DIST_URL" -o "$TMP_ZIP"
  unzip -q "$TMP_ZIP" -d "$TMP_DIR"
  INNER="$(find "$TMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  cp -R "$INNER"/. "$DIST_DIR"/
  chmod +x "$MVN_BIN"
fi

exec "$MVN_BIN" "$@"
