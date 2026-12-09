# Known issues

What does not work yet on macOS 27, and what was not tried. Problems of the driver itself on macOS 26: the main repo's [Known issues](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS/blob/main/docs/KNOWN_ISSUES.md).

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

## English

### Known limits
- **Liberator Beta 10:** update from macOS 26 (the keeper asks), not with the Liberator app's **Install** on macOS 27: that one links a
  kernel collection without the RDNA4 drivers and renews the EFI startup files.
- H.264 / HEVC hardware decoding is not on macOS 27 yet (AV1 and VP9 are).
- The boot guard of macOS 26 does not exist on macOS 27, so the card runs with the firmware's clock settings.
- Setup Assistant stopped once at the account step on a fresh macOS 27 here.
- Bluetooth and Wi-Fi depend on your own drivers.

## Türkçe

### Bilinen sınırlar
- **Liberator Beta 10:** macOS 26'dan güncelleyin (bekçi sorar); macOS 27'deki Liberator uygulamasının **Install**'ını kullanmayın:
  RDNA4 sürücüleri olmadan bir çekirdek koleksiyonu bağlar ve EFI başlangıç dosyalarını yeniler.
- macOS 27'de H.264 / HEVC donanım çözme henüz yok (AV1 ve VP9 var).
- macOS 26'daki açılış bekçisi macOS 27'de yok; kart, firmware'in saat ayarlarıyla çalışır.
- Yeni kurulumda Kurulum Yardımcısı burada bir kez hesap adımında durdu.
- HDR, VRR ve döndürme macOS 27'de henüz denenmedi.
- Bluetooth ve Wi-Fi kendi sürücülerinize bağlıdır.

## 中文

### 已知限制
- **Liberator Beta 10**：请在 macOS 26 上更新（守护程序会询问），不要在 macOS 27 上使用 Liberator 应用的 **Install**：它会链接不含
  RDNA4 驱动的内核集合，并更新 EFI 启动文件。
- macOS 27 上暂无 H.264 / HEVC 硬件解码（AV1 和 VP9 已支持）。
- macOS 27 上没有 macOS 26 的启动守护，显卡使用固件的时钟设置运行。
- 全新安装时设置助理曾在账户步骤停住一次。
- HDR、VRR 和旋转尚未在 macOS 27 上测试。
- 蓝牙和 Wi-Fi 取决于你自己的驱动。
