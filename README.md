# SmartHome Sistem Modülü (Linux) / SmartHome System Module

**SmartHome Sistem Modülü**, Linux bilgisayarınızın arka planında sessizce çalışır ve **SmartHomeMobile** uygulaması üzerinden bilgisayarınızı yerel Wi-Fi (`5000` portu) veya Bulut Köprüsü (MQTT) ile uzaktan izlemenizi ve kontrol etmenizi sağlar.

> 📥 **En Güncel Sürümü İndir / Latest Release:** [GitHub Releases (Latest)](https://github.com/onderstudios/SmartHomeModul/releases/latest)

---

## 🚀 Kurulum (Türkçe)

### Seçenek 1 — Tüm Linux Dağıtımları İçin Tek Komutla Kurulum (Önerilen)
CachyOS, Arch, Manjaro, Ubuntu, Linux Mint, Debian, Fedora, openSUSE ve tüm 64-bit (`x86_64`) Linux dağıtımlarında tek komutla kurulur (uygulama menüsü kısayolu dahildir, sandbox kısıtı olmadan **%100 tüm özellikler** çalışır):

```bash
curl -fsSL https://raw.githubusercontent.com/onderstudios/SmartHomeModul/main/install.sh | bash
```

Kurulum bitince uygulama menüsünden **SmartHome Sistem Modülü** yazarak başlatabilirsiniz. Güncellemek istediğinizde aynı komutu tekrar çalıştırmanız yeterlidir.

### Seçenek 2 — Ubuntu / Debian / Linux Mint (`.deb` Paketi)
1. [Son Sürüm (Releases)](https://github.com/onderstudios/SmartHomeModul/releases/latest) sayfasından `smarthome-modul_*_amd64.deb` dosyasını indirin.
2. İndirdiğiniz dosyaya çift tıklayıp kurun (veya terminalden `sudo apt install ./smarthome-modul_*_amd64.deb`).

### Kaldırma
```bash
curl -fsSL https://raw.githubusercontent.com/onderstudios/SmartHomeModul/main/uninstall.sh | bash
```

---

## ✨ Özellikler
- **🔒 Uçtan Uca Şifreleme (AES-256-GCM + TLS 8883 + HMAC-SHA256):** Her PC'ye özel Eşleştirme Kodu (`XXXX-XXXX-...`) ile hem mobil veri (MQTT) hem yerel ağ (`5000` portu) trafiği tamamen şifreli, imzalı ve CSRF/tekrar saldırılarına karşı korumalıdır
- Gerçek zamanlı yerel IP, MAC adresi, pil seviyesi, şarj durumu, kilit durumu, uyku durumu ve Steam durumu
- Uzaktan ekran kilitleme, **uzaktan kilit açma** (root-sahibi kilitli yardımcı ile güvenli), yumuşak uyku / uyanma, kapatma, yeniden başlatma ve Wake-on-LAN
- **Ev Köprüsü (Home Relay):** SmartHomeMobile ile ev dışından yerel ağdaki akıllı cihazlara uçtan uca şifreli erişim
- Hızlı Steam başlatma (native Steam ve Flatpak Steam uyumlu)
- PC açıldığında otomatik başlatma ve tek tıkla Oto-Oturum / Güvenlik Duvarı / WoL kurulumu
- Hem **Wayland** hem **X11** masaüstü ortamlarıyla uyumlu (KDE Plasma, GNOME, XFCE vb.)

---

## 🌍 Installation (English)

### Option 1 — One-Line Installer for All 64-bit Linux Distros (Recommended)
Installs cleanly into your user directory with application menu integration and full unrestricted functionality (remote unlock, autologin, WoL, firewall, autostart):

```bash
curl -fsSL https://raw.githubusercontent.com/onderstudios/SmartHomeModul/main/install.sh | bash
```

### Option 2 — Ubuntu / Debian / Linux Mint (`.deb` Package)
Download `smarthome-modul_*_amd64.deb` from [Latest Release](https://github.com/onderstudios/SmartHomeModul/releases/latest) and install via your software installer or:
```bash
sudo apt install ./smarthome-modul_*_amd64.deb
```

### Uninstall
```bash
curl -fsSL https://raw.githubusercontent.com/onderstudios/SmartHomeModul/main/uninstall.sh | bash
```

---

## 📄 Lisans / License
Bu yazılım **Önder Studios**'a ait kapalı kaynak (Proprietary) yazılımdır. Kullanım koşulları için [EULA.txt](EULA.txt) dosyasına bakın.  
*This software is proprietary, closed-source software owned by **Önder Studios**. See [EULA.txt](EULA.txt) for license terms.*
