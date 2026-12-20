#!/usr/bin/env bash
set -euo pipefail

# Detect architecture
case "$(uname -m)" in
  x86_64)  ARCH="x64" ;;
  aarch64) ARCH="arm64" ;;
  *)
    echo "Unsupported architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

INSTALL_DIR="$HOME/.local/share/lua-language-server"
BIN_LINK="$HOME/.local/bin/lua-language-server"

# Get currently installed version (empty if not installed)
INSTALLED_VERSION=""
if [[ -x "$BIN_LINK" ]]; then
  INSTALLED_VERSION="$("$BIN_LINK" --version 2>/dev/null | head -n1 | tr -d '[:space:]')"
fi

# Fetch latest release tag from GitHub
LATEST_VERSION="$(curl -fsSL https://api.github.com/repos/LuaLS/lua-language-server/releases/latest \
  | grep -oP '"tag_name":\s*"\K[^"]+')"

if [[ -z "$LATEST_VERSION" ]]; then
  echo "Failed to fetch latest lua-language-server version." >&2
  exit 1
fi

# Normalize leading 'v' if present for comparison
if [[ -n "$INSTALLED_VERSION" && "${INSTALLED_VERSION#v}" == "${LATEST_VERSION#v}" ]]; then
  echo "lua-language-server is already up to date (${INSTALLED_VERSION})."
  exit 0
fi

if [[ -n "$INSTALLED_VERSION" ]]; then
  echo "Updating lua-language-server: ${INSTALLED_VERSION} -> ${LATEST_VERSION} (${ARCH})..."
else
  echo "Installing lua-language-server ${LATEST_VERSION} (${ARCH})..."
fi

URL="https://github.com/LuaLS/lua-language-server/releases/download/${LATEST_VERSION}/lua-language-server-${LATEST_VERSION}-linux-${ARCH}.tar.gz"
TMP_TAR="$(mktemp /tmp/lua-ls-XXXXXX.tar.gz)"
trap 'rm -f "$TMP_TAR"' EXIT

curl -fL "$URL" -o "$TMP_TAR"

# Verify archive before touching the existing install
tar -tzf "$TMP_TAR" >/dev/null

# Clean replace
rm -rf "$INSTALL_DIR" "$BIN_LINK"
mkdir -p "$INSTALL_DIR" "$(dirname "$BIN_LINK")"
tar -xzf "$TMP_TAR" -C "$INSTALL_DIR"
ln -sf "$INSTALL_DIR/bin/lua-language-server" "$BIN_LINK"

echo "Done! Current version: $("$BIN_LINK" --version)"

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo 'Note: Add ~/.local/bin to your PATH: export PATH="$HOME/.local/bin:$PATH"'
fi
