#!/bin/sh
set -eu

GRADLE_VERSION="9.0.0"
WRAPPER_DIR="gradle/wrapper"
JAR_PATH="$WRAPPER_DIR/gradle-wrapper.jar"
PROPS_PATH="$WRAPPER_DIR/gradle-wrapper.properties"

if [ ! -f "$JAR_PATH" ]; then
  mkdir -p "$WRAPPER_DIR"

  if [ ! -f "$PROPS_PATH" ]; then
    cat <<EOF > "$PROPS_PATH"
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF
  fi

  JAR_URL="https://raw.githubusercontent.com/gradle/gradle/v${GRADLE_VERSION}/gradle/wrapper/gradle-wrapper.jar"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$JAR_URL" -o "$JAR_PATH"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$JAR_PATH" "$JAR_URL"
  else
    echo "Error: neither curl nor wget is available to download gradle-wrapper.jar" >&2
    exit 1
  fi
fi

if command -v gradle >/dev/null 2>&1; then
  exec gradle "$@"
fi

DIST_URL=$(grep -E '^distributionUrl=' "$PROPS_PATH" | sed 's/^distributionUrl=//; s/\\//g')
ZIP_NAME=$(basename "$DIST_URL")
CACHE_DIR="${GRADLE_USER_HOME:-$HOME/.gradle}/wrapper/dists/klash-bootstrap"
DIST_DIR="$CACHE_DIR/extracted"

if [ ! -d "$DIST_DIR" ]; then
  mkdir -p "$CACHE_DIR"
  ARCHIVE="$CACHE_DIR/$ZIP_NAME"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$DIST_URL" -o "$ARCHIVE"
  else
    wget -qO "$ARCHIVE" "$DIST_URL"
  fi
  unzip -q "$ARCHIVE" -d "$DIST_DIR"
fi

GRADLE_BIN=$(find "$DIST_DIR" -maxdepth 3 -type f -name "gradle" | head -n 1)
chmod +x "$GRADLE_BIN"
exec "$GRADLE_BIN" "$@"
