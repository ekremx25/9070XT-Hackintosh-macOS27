# Install, update, uninstall

How to put the RDNA4 driver on macOS 27 from macOS 26, and what the installer changes. Settings: [SETTINGS.md](SETTINGS.md). Liberator updates: [LIBERATOR-UPDATES.md](LIBERATOR-UPDATES.md).

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

## English

### You need
1. **macOS 26 (Tahoe) with RDNA4 0.1.2 or newer installed and working** (from the macOS 26 repo above). The installer runs there: macOS 27's
   own `kmutil` cannot link drivers, and the drivers are taken from your macOS 26 install.
2. **macOS 27.2, build 26B123**, installed with **NullMoth Liberator Beta 8 or Beta 9** (follow Liberator's own guide). Use Liberator's
   **"apple"** graphics path, not "nvidia" or "test".
3. **The OpenCore EFI that boots macOS 27** (Liberator stages its own). It must already boot macOS 27 to the text screen.

Do not update macOS 27 itself: the driver knows only build 26B123.

### Install
1. Boot macOS 26. Make sure the macOS 27 volume and its Data volume are mounted (Disk Utility).
2. Open the DMG and run **RDNA4 macOS 27 Install**. Check the disk and EFI it found, choose **Install / repair**, enter your password.
3. Restart and pick macOS 27 in the boot menu.
4. After the first boot of macOS 27, quit and reopen Safari once (the video plug-in is placed at that boot).

**Already installed an older package?** Download the new DMG and run **Install / repair** once on macOS 26.

**Uninstall:** run the installer again and choose **Uninstall**. It puts back the EFI and macOS 27 files from before the first install.

### What the installer changes
Everything replaced is backed up.

- **EFI:** `Navi48Bringup27.kext` (kernel driver 0.1.160, MinKernel 27.0.0); the macOS 26 entry gets MaxKernel 26.99.99. In the
  boot-args only your own macOS 26 fan setting (`navi48-fan-zero`, `navi48-fan-curve`, and `navi48-vcnrt` when it is not 2).
- **macOS 27 kernel collection:** RDNA4FB 0.0.60 + Navi48Accel 0.0.25 are linked into the auxiliary collection (kexts already in it,
  e.g. Liberator's NMXAudio, are linked again).
- **Metal:** the Metal 286 bundle with its macOS 27 executable.
- **Services on macOS 27:** the shader translate service, the application allow-list service and the helper `com.rdna4.fix27`.
- **Video:** the plug-in `Navi48AV1Decoder.bundle` (your macOS 26 copy); the helper puts it on the system volume at the first boot.
- **On macOS 26:** a keeper (`com.rdna4.keep27`) that puts the driver back if something replaced it and copies a changed fan setting.

## Türkçe

### Gerekenler
1. Bu PC'de **RDNA4 0.1.2 veya daha yenisi kurulu ve çalışan macOS 26 (Tahoe)**. Kurucu orada çalışır; sürücüler macOS 26 kurulumunuzdan alınır.
2. **NullMoth Liberator Beta 8 veya Beta 9** ile kurulmuş **macOS 27.2 (26B123)**. Liberator'ın **"apple"** grafik yolunu kullanın.
3. **macOS 27'yi açabilen OpenCore EFI.** macOS 27 en azından yazı ekranına kadar açılıyor olmalı.

macOS 27'yi güncellemeyin: sürücü yalnızca 26B123'ü tanır.

### Kurulum
1. macOS 26'yı açın. macOS 27 ve Data birimleri bağlı olsun (Disk İzlencesi).
2. DMG'deki **RDNA4 macOS 27 Install** uygulamasını açın. Bulduğu diski ve EFI'yi kontrol edin, **Install / repair**'i seçin,
   parolanızı girin.
3. Yeniden başlatıp açılış menüsünden macOS 27'yi seçin.
4. macOS 27'nin ilk açılışından sonra Safari'yi bir kez kapatıp açın (video eklentisi o açılışta yerine konur).

**Eski paketi kurduysanız:** yeni DMG'yi indirip macOS 26'da **Install / repair**'i bir kez çalıştırın.

**Kaldırma:** kurucuyu yeniden açıp **Uninstall**'ı seçin. EFI ve macOS 27 dosyaları ilk kurulumdan önceki hâline döner.

## 中文

### 需要
1. 本机 **macOS 26 (Tahoe) 已安装并正常运行 RDNA4 0.1.2 或更新版本**。安装程序在 macOS 26 上运行，驱动取自你的 macOS 26 安装。
2. 用 **NullMoth Liberator Beta 8 或 Beta 9** 安装的 **macOS 27.2（26B123）**，使用 Liberator 的 **"apple"** 图形路径。
3. **能启动 macOS 27 的 OpenCore EFI**，macOS 27 至少要能启动到文字界面。

请勿更新 macOS 27：驱动只支持 26B123。

### 安装
1. 启动 macOS 26，确保 macOS 27 卷及其 Data 卷已装载（磁盘工具）。
2. 打开 DMG 中的 **RDNA4 macOS 27 Install**，确认找到的磁盘和 EFI，选择 **Install / repair** 并输入密码。
3. 重启后从启动菜单选择 macOS 27。
4. macOS 27 首次启动后，退出并重新打开一次 Safari（视频插件在那次启动时放置）。

**已安装旧包的用户：** 下载新的 DMG，在 macOS 26 上运行一次 **Install / repair**。

**卸载：** 再次运行安装程序并选择 **Uninstall**，EFI 和 macOS 27 的文件会恢复到首次安装之前的状态。
