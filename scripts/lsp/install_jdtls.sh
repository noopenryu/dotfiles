#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://download.eclipse.org/jdtls/milestones"
INSTALL_DIR="$HOME/.local/share/jdtls"
BIN_LINK="$HOME/.local/bin/jdtls"
VERSION_FILE="$INSTALL_DIR/.version"
CACHE_DIR="$HOME/.cache/nvim/jdtls/workspace"

CLEAN_CACHE=false
if [[ "${1:-}" == "--clean-cache" ]]; then
  CLEAN_CACHE=true
fi

# 1. Lấy version milestone mới nhất từ Eclipse
echo "Checking latest jdtls milestone..."
LATEST_VERSION="$(
  curl -fsSL "$BASE_URL/" \
    | grep -oE "href=['\"](/jdtls/milestones/)?[0-9]+\.[0-9]+\.[0-9]+/?['\"]" \
    | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' \
    | sort -V \
    | tail -n 1 || true
)"

if [[ -z "$LATEST_VERSION" ]]; then
  echo "Failed to fetch latest jdtls version from $BASE_URL" >&2
  exit 1
fi

# 2. Lấy tên file .tar.gz mới nhất trong thư mục version đó
TAR_NAME="$(
  curl -fsSL "$BASE_URL/$LATEST_VERSION/latest.txt" 2>/dev/null | tr -d '[:space:]' || true
)"
if [[ -z "$TAR_NAME" || "$TAR_NAME" != *.tar.gz ]]; then
  TAR_NAME="$(
    curl -fsSL "$BASE_URL/$LATEST_VERSION/" \
      | grep -oE 'jdt-language-server-[0-9.]+-[0-9]+\.tar\.gz' \
      | sort -u \
      | tail -n 1
  )"
fi

if [[ -z "$TAR_NAME" ]]; then
  echo "Failed to find tarball name for jdtls $LATEST_VERSION" >&2
  exit 1
fi

# 3. So sánh với bản đang cài (dựa trên file .version lưu tên tarball)
INSTALLED_TAR=""
if [[ -f "$VERSION_FILE" ]]; then
  INSTALLED_TAR="$(cat "$VERSION_FILE")"
fi

if [[ "$INSTALLED_TAR" == "$TAR_NAME" && -x "$BIN_LINK" ]]; then
  echo "jdtls is already up to date ($LATEST_VERSION)."
else
  URL="$BASE_URL/$LATEST_VERSION/$TAR_NAME"
  TMP_TAR="$(mktemp /tmp/jdtls-XXXXXX.tar.gz)"
  TMP_LOMBOK_DIR=""
  trap 'rm -f "$TMP_TAR"; [[ -n "$TMP_LOMBOK_DIR" ]] && rm -rf "$TMP_LOMBOK_DIR"' EXIT

  if [[ -n "$INSTALLED_TAR" ]]; then
    echo "Updating jdtls -> $LATEST_VERSION ($TAR_NAME)..."
  else
    echo "Installing jdtls $LATEST_VERSION ($TAR_NAME)..."
  fi

  # Tải về /tmp và kiểm tra toàn vẹn trước khi đụng vào bản cũ
  curl -fL "$URL" -o "$TMP_TAR"
  tar -tzf "$TMP_TAR" >/dev/null

  # Giữ lại lombok.jar (và .lombok-version) nếu đã cài trong $INSTALL_DIR
  if [[ -f "$INSTALL_DIR/lombok.jar" ]]; then
    TMP_LOMBOK_DIR="$(mktemp -d /tmp/jdtls-lombok-XXXXXX)"
    cp -p "$INSTALL_DIR/lombok.jar" "$TMP_LOMBOK_DIR/lombok.jar"
    if [[ -f "$INSTALL_DIR/.lombok-version" ]]; then
      cp -p "$INSTALL_DIR/.lombok-version" "$TMP_LOMBOK_DIR/.lombok-version"
    fi
  fi

  # Xoá sạch bản cũ & cài bản mới
  rm -rf "$INSTALL_DIR" "$BIN_LINK"
  mkdir -p "$INSTALL_DIR" "$(dirname "$BIN_LINK")"
  tar -xzf "$TMP_TAR" -C "$INSTALL_DIR"
  echo "$TAR_NAME" > "$VERSION_FILE"
  ln -sf "$INSTALL_DIR/bin/jdtls" "$BIN_LINK"

  if [[ -n "$TMP_LOMBOK_DIR" ]]; then
    cp -p "$TMP_LOMBOK_DIR/lombok.jar" "$INSTALL_DIR/lombok.jar"
    if [[ -f "$TMP_LOMBOK_DIR/.lombok-version" ]]; then
      cp -p "$TMP_LOMBOK_DIR/.lombok-version" "$INSTALL_DIR/.lombok-version"
    fi
    echo "Preserved existing lombok.jar in $INSTALL_DIR."
  fi

  echo "Installed jdtls $LATEST_VERSION successfully."
fi

# 4. Cleanup rác phiên bản cũ & config thừa để tối ưu dung lượng
# Xoá các thư mục jdtls cũ có tên dạng jdtls-1.x.x hoặc jdt-language-server-* nếu tồn tại
find "$HOME/.local/share" -maxdepth 1 -type d \( -name 'jdtls-*' -o -name 'jdt-language-server-*' \) -exec rm -rf {} + 2>/dev/null || true
# Dọn các file tarball tạm bị sót lại trong /tmp
rm -f /tmp/jdtls-*.tar.gz 2>/dev/null || true

# 5. Dọn cache workspace nếu chạy kèm --clean-cache
if [[ "$CLEAN_CACHE" == true ]]; then
  if [[ -d "$CACHE_DIR" ]]; then
    echo "Cleaning jdtls workspace cache at $CACHE_DIR..."
    rm -rf "$CACHE_DIR"
    echo "Workspace cache cleared. (JDTLS will rebuild it on next Neovim open.)"
  else
    echo "No workspace cache found at $CACHE_DIR."
  fi
fi

# Kiểm tra dung lượng hiện tại
echo "Disk usage:"
du -sh "$INSTALL_DIR" 2>/dev/null || true
[[ -d "$CACHE_DIR" ]] && du -sh "$CACHE_DIR" 2>/dev/null || true

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo 'Note: Add ~/.local/bin to your PATH: export PATH="$HOME/.local/bin:$PATH"'
fi
