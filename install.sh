#!/usr/bin/env bash
set -euo pipefail

REPO="onderstudios/SmartHomeModul"
APP_ID="io.github.onderstudios.SmartHomeModul"
IS_TR=0
if [[ "${LC_ALL:-${LANG:-}}" == tr_* ]]; then
  IS_TR=1
fi

msg() {
  if [[ "$IS_TR" -eq 1 ]]; then
    echo "$1"
  else
    echo "$2"
  fi
}

fail() {
  if [[ "$IS_TR" -eq 1 ]]; then
    echo "HATA: $1" >&2
  else
    echo "ERROR: $2" >&2
  fi
  exit 1
}

ARCH="$(uname -m)"
if [[ "$ARCH" != "x86_64" ]]; then
  fail "Şu an yalnızca 64-bit (x86_64) Linux sistemler destekleniyor (algılanan: $ARCH)." \
       "Only 64-bit (x86_64) Linux systems are currently supported (detected: $ARCH)."
fi

for cmd in curl tar sha256sum; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    fail "'$cmd' komutu bulunamadı. Lütfen önce '$cmd' paketini kurun." \
         "Required command '$cmd' not found. Please install '$cmd' first."
  fi
done

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  INSTALL_DIR="/opt/smarthome-modul"
  BIN_LINK="/usr/local/bin/smarthome-modul"
  DESKTOP_DIR="/usr/share/applications"
  ICON_DIR="/usr/share/icons/hicolor/256x256/apps"
  ICON_ROOT="/usr/share/icons/hicolor"
else
  INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/smarthome-modul"
  BIN_DIR="$HOME/.local/bin"
  BIN_LINK="$BIN_DIR/smarthome-modul"
  DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  ICON_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/256x256/apps"
  ICON_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor"
fi

msg "=== SmartHome Sistem Modülü (Linux) Kurulumu ===" \
    "=== SmartHome System Module (Linux) Installer ==="

msg "[1/4] En güncel sürüm kontrol ediliyor..." \
    "[1/4] Checking latest release..."

LATEST_TAG=""
EFFECTIVE_URL="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${REPO}/releases/latest" 2>/dev/null || true)"
if [[ "$EFFECTIVE_URL" == */releases/tag/* ]]; then
  LATEST_TAG="${EFFECTIVE_URL##*/releases/tag/}"
  LATEST_TAG="${LATEST_TAG%%[?#]*}"
fi

if [[ -z "$LATEST_TAG" ]]; then
  LATEST_TAG="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" 2>/dev/null | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 || true)"
fi

if [[ -z "$LATEST_TAG" ]]; then
  fail "En son sürüm bilgisi alınamadı. İnternet bağlantınızı kontrol edip tekrar deneyin." \
       "Could not detect latest release tag. Please check your internet connection."
fi

VERSION="${LATEST_TAG#v}"
TAR_NAME="smarthome-modul-${VERSION}-linux-x64.tar.gz"
BASE_DL="https://github.com/${REPO}/releases/download/${LATEST_TAG}"

msg "[2/4] SmartHome Sistem Modülü v${VERSION} indiriliyor..." \
    "[2/4] Downloading SmartHome System Module v${VERSION}..."

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fL --progress-bar "${BASE_DL}/${TAR_NAME}" -o "${TMP_DIR}/${TAR_NAME}"
curl -fsSL "${BASE_DL}/${TAR_NAME}.sha256" -o "${TMP_DIR}/${TAR_NAME}.sha256"

EXPECTED_SHA="$(awk '{print $1}' "${TMP_DIR}/${TAR_NAME}.sha256")"
ACTUAL_SHA="$(sha256sum "${TMP_DIR}/${TAR_NAME}" | awk '{print $1}')"
if [[ -z "$EXPECTED_SHA" || "$EXPECTED_SHA" != "$ACTUAL_SHA" ]]; then
  fail "İndirilen dosyanın SHA-256 doğrulaması başarısız oldu." \
       "SHA-256 checksum verification failed for downloaded archive."
fi

msg "[3/4] Dosyalar kuruluyor (${INSTALL_DIR})..." \
    "[3/4] Installing files (${INSTALL_DIR})..."

if command -v pkill >/dev/null 2>&1; then
  pkill -x SmartHomeModul.Linux >/dev/null 2>&1 || true
  sleep 0.4
fi

mkdir -p "$TMP_DIR/extract"
tar -xzf "${TMP_DIR}/${TAR_NAME}" -C "$TMP_DIR/extract"

rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR" "$(dirname "$BIN_LINK")" "$DESKTOP_DIR" "$ICON_DIR"
cp -a "$TMP_DIR/extract/." "$INSTALL_DIR/"
chmod 0755 "$INSTALL_DIR/SmartHomeModul.Linux"
ln -sf "$INSTALL_DIR/SmartHomeModul.Linux" "$BIN_LINK"

if [[ -f "$INSTALL_DIR/smarthome-modul.png" ]]; then
  cp "$INSTALL_DIR/smarthome-modul.png" "${ICON_DIR}/${APP_ID}.png"
else
  curl -fsSL "https://raw.githubusercontent.com/${REPO}/main/snap/gui/smarthome-modul.png" \
    -o "${ICON_DIR}/${APP_ID}.png" 2>/dev/null || true
fi

msg "[4/4] Uygulama menüsü kısayolu oluşturuluyor..." \
    "[4/4] Creating application launcher entry..."

cat > "${DESKTOP_DIR}/${APP_ID}.desktop" << EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=SmartHome System Module
Name[tr]=SmartHome Sistem Modülü
Comment=Remote PC power, sleep, lock/unlock, Steam, and Home Relay companion for SmartHomeMobile
Comment[tr]=SmartHomeMobile için uzaktan bilgisayar güç, uyku, kilit açma, Steam ve Ev Köprüsü modülü
Exec="${INSTALL_DIR}/SmartHomeModul.Linux"
Icon=${APP_ID}
Terminal=false
Categories=Utility;Network;
Keywords=SmartHome;Remote;Wake;Power;MQTT;
StartupNotify=true
StartupWMClass=SmartHomeModul.Linux
EOF
chmod 0644 "${DESKTOP_DIR}/${APP_ID}.desktop"

# Update existing autostart entry if user already enabled it
AUTOSTART_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/${APP_ID}.desktop"
if [[ "${EUID:-$(id -u)}" -ne 0 && -f "$AUTOSTART_FILE" ]]; then
  sed -i "s|^Exec=.*|Exec=\"${INSTALL_DIR}/SmartHomeModul.Linux\" --silent|" "$AUTOSTART_FILE" || true
fi

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q "$DESKTOP_DIR" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f "$ICON_ROOT" >/dev/null 2>&1 || true
fi
if command -v kbuildsycoca6 >/dev/null 2>&1; then
  kbuildsycoca6 >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
  kbuildsycoca5 >/dev/null 2>&1 || true
fi

echo ""
msg "✅ SmartHome Sistem Modülü v${VERSION} başarıyla kuruldu!" \
    "✅ SmartHome System Module v${VERSION} installed successfully!"
msg "Başlatmak için uygulama menüsünden 'SmartHome Sistem Modülü' yazıp açabilirsiniz" \
    "Launch 'SmartHome System Module' from your application menu,"
msg "veya terminalden şu komutu çalıştırabilirsiniz: ${BIN_LINK}" \
    "or run from terminal: ${BIN_LINK}"
