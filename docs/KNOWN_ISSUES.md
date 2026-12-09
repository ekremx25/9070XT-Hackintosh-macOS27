# Known issues

What does not work yet on macOS 27, and what was not tried. Problems of the driver itself on macOS 26: the main repo's [Known issues](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS/blob/main/docs/KNOWN_ISSUES.md).

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

## English

### Known limits
- **Liberator Beta 10** (9 Dec 2026) is not checked yet. Its Install on macOS 27 renews the startup files (on PCs it replaces the
  platform driver); this package was checked with Beta 8 and Beta 9. Back up the macOS 27 EFI before you update, and run
  **Install / repair** from macOS 26 once afterwards if the driver is gone.
- H.264 / HEVC hardware decoding is not on macOS 27 yet (AV1 and VP9 are).
- The boot guard of macOS 26 does not exist on macOS 27, so the card runs with the firmware's clock settings.
- Setup Assistant stopped once at the account step on a fresh macOS 27 here.
- Bluetooth and Wi-Fi depend on your own drivers.

## Türkçe

### Bilinen sınırlar
- **Liberator Beta 10** (9 Aralık 2026) henüz denenmedi. macOS 27'deki Install başlangıç dosyalarını yeniler (PC'lerde platform
  sürücüsünü değiştirir); bu paket Beta 8 ve Beta 9 ile denendi. Güncellemeden önce macOS 27 EFI'sini yedekleyin; sürücü düşerse
  macOS 26'dan **Install / repair**'i bir kez çalıştırın.
- macOS 27'de H.264 / HEVC donanım çözme henüz yok (AV1 ve VP9 var).
- macOS 26'daki açılış bekçisi macOS 27'de yok; kart, firmware'in saat ayarlarıyla çalışır.
- Yeni kurulumda Kurulum Yardımcısı burada bir kez hesap adımında durdu.
- HDR, VRR ve döndürme macOS 27'de henüz denenmedi.
- Bluetooth ve Wi-Fi kendi sürücülerinize bağlıdır.

## 中文

### 已知限制
- **Liberator Beta 10**（2026 年 12 月 9 日）尚未验证。它在 macOS 27 上的 Install 会更新启动文件（在 PC 上替换平台驱动）；本包已在
  Beta 8 和 Beta 9 上验证。更新前请备份 macOS 27 的 EFI；如果驱动丢失，请在 macOS 26 上运行一次 **Install / repair**。
- macOS 27 上暂无 H.264 / HEVC 硬件解码（AV1 和 VP9 已支持）。
- macOS 27 上没有 macOS 26 的启动守护，显卡使用固件的时钟设置运行。
- 全新安装时设置助理曾在账户步骤停住一次。
- HDR、VRR 和旋转尚未在 macOS 27 上测试。
- 蓝牙和 Wi-Fi 取决于你自己的驱动。
