#!/usr/bin/env bash
set -euo pipefail

MAVEN_BASE_URL="https://repo1.maven.org/maven2/org/projectlombok/lombok"
INSTALL_DIR="$HOME/.local/share/jdtls"
LOMBOK_JAR="$INSTALL_DIR/lombok.jar"
VERSION_FILE="$INSTALL_DIR/.lombok-version"

FORCE=false
if [[ "${1:-}" == "--force" ]]; then
  FORCE=true
fi

# 1. Fetch latest Lombok version from Maven Central
echo "Checking latest lombok version..."
METADATA_XML="$(curl -fsSL "$MAVEN_BASE_URL/maven-metadata.xml" || true)"
LATEST_VERSION="$(
  printf '%s\n' "$METADATA_XML" \
    | sed -n 's/.*<release>\([^<]*\)<\/release>.*/\1/p' \
    | head -n 1 \
    | tr -d '[:space:]' || true
)"
if [[ -z "$LATEST_VERSION" ]]; then
  LATEST_VERSION="$(
    printf '%s\n' "$METADATA_XML" \
      | sed -n 's/.*<latest>\([^<]*\)<\/latest>.*/\1/p' \
      | head -n 1 \
      | tr -d '[:space:]' || true
  )"
fi

if [[ -z "$LATEST_VERSION" || ! "$LATEST_VERSION" =~ ^[0-9]+(\.[0-9]+)+([-.][A-Za-z0-9]+)?$ ]]; then
  echo "Failed to fetch latest lombok version from $MAVEN_BASE_URL/maven-metadata.xml" >&2
  exit 1
fi

# 2. Detect currently installed version
INSTALLED_VERSION=""
if [[ -f "$LOMBOK_JAR" && -r "$LOMBOK_JAR" ]]; then
  if [[ -f "$VERSION_FILE" ]]; then
    INSTALLED_VERSION="$(tr -d '[:space:]' < "$VERSION_FILE" || true)"
  elif command -v unzip >/dev/null 2>&1; then
    INSTALLED_VERSION="$(
      unzip -p "$LOMBOK_JAR" META-INF/MANIFEST.MF 2>/dev/null \
        | sed -n 's/^\(Lombok-Version\|Implementation-Version\|Bundle-Version\):[[:space:]]*\(.*\)$/\2/p' \
        | head -n 1 \
        | tr -d '\r[:space:]' || true
    )"
  fi
fi

# 3. Download, verify, replace old version
if [[ "$FORCE" != true && "$INSTALLED_VERSION" == "$LATEST_VERSION" && -f "$LOMBOK_JAR" ]]; then
  echo "lombok is already up to date ($LATEST_VERSION)."
else
  if [[ -n "$INSTALLED_VERSION" ]]; then
    echo "Updating lombok: $INSTALLED_VERSION -> $LATEST_VERSION..."
  else
    echo "Installing lombok $LATEST_VERSION..."
  fi

  JAR_URL="$MAVEN_BASE_URL/$LATEST_VERSION/lombok-$LATEST_VERSION.jar"
  TMP_JAR="$(mktemp /tmp/lombok-XXXXXX.jar)"
  trap 'rm -f "$TMP_JAR"' EXIT

  curl -fL "$JAR_URL" -o "$TMP_JAR"

  # Verify SHA1 checksum when available
  EXPECTED_SHA1="$(curl -fsSL "${JAR_URL}.sha1" 2>/dev/null | awk '{print $1}' | tr -d '[:space:]' || true)"
  if [[ -n "$EXPECTED_SHA1" ]] && command -v sha1sum >/dev/null 2>&1; then
    ACTUAL_SHA1="$(sha1sum "$TMP_JAR" | awk '{print $1}')"
    if [[ "$ACTUAL_SHA1" != "$EXPECTED_SHA1" ]]; then
      echo "SHA1 checksum mismatch for lombok-$LATEST_VERSION.jar (expected $EXPECTED_SHA1, got $ACTUAL_SHA1)" >&2
      exit 1
    fi
  fi

  # Verify JAR archive integrity before touching existing install
  if command -v unzip >/dev/null 2>&1; then
    unzip -tq "$TMP_JAR" >/dev/null
  elif command -v jar >/dev/null 2>&1; then
    jar tf "$TMP_JAR" >/dev/null
  fi

  mkdir -p "$INSTALL_DIR"
  rm -f "$LOMBOK_JAR" "$VERSION_FILE"
  chmod 644 "$TMP_JAR"
  mv -f "$TMP_JAR" "$LOMBOK_JAR"
  echo "$LATEST_VERSION" > "$VERSION_FILE"

  echo "Installed lombok $LATEST_VERSION to $LOMBOK_JAR successfully."
fi

# 4. Auto-clean old versioned lombok jars and leftover temp files
find "$INSTALL_DIR" -maxdepth 1 \( -type f -o -type l \) -name 'lombok-*.jar' -delete 2>/dev/null || true
rm -f /tmp/lombok-*.jar 2>/dev/null || true

# 5. Summary
echo "Disk usage:"
du -sh "$LOMBOK_JAR" 2>/dev/null || true

if [[ ! -x "$HOME/.local/bin/jdtls" ]]; then
  echo "Note: jdtls is not installed at ~/.local/bin/jdtls. Run install_jdtls.sh to install it."
fi
