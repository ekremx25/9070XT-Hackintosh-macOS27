# Known issues

What does not work yet on macOS 27, and what was not tried. Problems of the driver itself on macOS 26: the main repo's [Known issues](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS/blob/main/docs/KNOWN_ISSUES.md).

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

## English

### Known limits
- **Liberator Beta 10:** prefer the update from macOS 26 (the keeper asks). The Liberator app's **Install** on macOS 27 also renews the
  EFI startup files in Beta 10; that was not tried with this package. If the driver is gone afterwards, run **Install / repair** on macOS 26.
- H.264 / HEVC hardware decoding is not on macOS 27 yet (AV1 and VP9 are).
- The boot guard of macOS 26 does not exist on macOS 27, so the card runs with the firmware's clock settings.
- Setup Assistant stopped once at the account step on a fresh macOS 27 here.
- Bluetooth and Wi-Fi depend on your own drivers.

## Türkçe

### Bilinen sınırlar
- **Liberator Beta 10:** macOS 26'dan güncellemeyi tercih edin (bekçi sorar). Beta 10'da macOS 27'deki Liberator uygulamasının **Install**'ı
  EFI başlangıç dosyalarını da yeniler; bu paketle denenmedi. Sonrasında sürücü düşerse macOS 26'da **Install / repair**'i çalıştırın.
- macOS 27'de H.264 / HEVC donanım çözme henüz yok (AV1 ve VP9 var).
- macOS 26'daki açılış bekçisi macOS 27'de yok; kart, firmware'in saat ayarlarıyla çalışır.
- Yeni kurulumda Kurulum Yardımcısı burada bir kez hesap adımında durdu.
- HDR, VRR ve döndürme macOS 27'de henüz denenmedi.
- Bluetooth ve Wi-Fi kendi sürücülerinize bağlıdır.

## 中文

### 已知限制
- **Liberator Beta 10**：建议在 macOS 26 上更新（守护程序会询问）。Beta 10 中 macOS 27 上 Liberator 应用的 **Install** 还会更新 EFI
  启动文件，本包未验证这一点。如果之后驱动丢失，请在 macOS 26 上运行 **Install / repair**。
- macOS 27 上暂无 H.264 / HEVC 硬件解码（AV1 和 VP9 已支持）。
- macOS 27 上没有 macOS 26 的启动守护，显卡使用固件的时钟设置运行。
- 全新安装时设置助理曾在账户步骤停住一次。
- HDR、VRR 和旋转尚未在 macOS 27 上测试。
- 蓝牙和 Wi-Fi 取决于你自己的驱动。
