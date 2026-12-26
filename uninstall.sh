#!/usr/bin/env bash
set -euo pipefail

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

if command -v pkill >/dev/null 2>&1; then
  pkill -x SmartHomeModul.Linux >/dev/null 2>&1 || true
  sleep 0.3
fi

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  rm -rf /opt/smarthome-modul
  rm -f /usr/local/bin/smarthome-modul
  rm -f "/usr/share/applications/${APP_ID}.desktop"
  rm -f /usr/share/icons/hicolor/*/apps/"${APP_ID}.png"
  DESKTOP_DIR="/usr/share/applications"
  ICON_ROOT="/usr/share/icons/hicolor"
else
  DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
  CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
  rm -rf "${DATA_HOME}/smarthome-modul"
  rm -f "$HOME/.local/bin/smarthome-modul"
  rm -f "${DATA_HOME}/applications/${APP_ID}.desktop"
  rm -f "${DATA_HOME}/icons/hicolor/"*/apps/"${APP_ID}.png"
  rm -f "${CONFIG_HOME}/autostart/${APP_ID}.desktop"
  DESKTOP_DIR="${DATA_HOME}/applications"
  ICON_ROOT="${DATA_HOME}/icons/hicolor"
fi

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q "$DESKTOP_DIR" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f "$ICON_ROOT" >/dev/null 2>&1 || true
fi

msg "✅ SmartHome Sistem Modülü kaldırıldı." \
    "✅ SmartHome System Module has been uninstalled."
msg "(Not: Daha önce sistem ayarlarını kurduysanız, /etc/sudoers.d/smarthome-unlock ve oto-oturum ayarlarını kaldırmak için uygulamayı silmeden önce 'Kayıtlı Şifreyi ve Oto-Oturumu Kaldır' butonunu kullanabilirsiniz.)" \
    "(Note: If you enabled system setup rules earlier, use 'Remove Saved Settings & Auto-Login' inside the app before uninstalling.)"
