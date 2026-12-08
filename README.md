# RX 9070 XT on macOS 27 "Golden Gate" (Hackintosh)

The RDNA4 driver ([9070XT-9060XT-Hackintosh-macOS](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS), release 0.1.2)
on **macOS 27.2 (build 26B123)** on an x86 PC, on top of [NullMoth Liberator](https://github.com/nullmoth/liberator) Beta 8 / Beta 9.
Metal, 4K at 160 Hz and a second monitor at 165 Hz work; HDR, VRR and rotation are in the driver but not yet tried on macOS 27.

![macOS 27 with an RX 9070 XT](docs/macos27-rx9070xt.jpg)

> **Experimental.** Tested on ONE machine: AMD Ryzen, RX 9070 XT, main monitor 4K 160 Hz + second monitor 1080p 165 Hz on DisplayPort.
> The RX 9060 XT and other boards are not tried on macOS 27. Keep macOS 26 on another disk / volume: the installer runs there.

**Download:** [Releases](../../releases/latest) → `RDNA4-macOS27-0.1.2.dmg`

### English
**You need**
1. macOS 26 (Tahoe) on this PC with **RDNA4 0.1.2** installed and working (from the macOS 26 repo above). The macOS 27 installer runs
   there: macOS 27's own `kmutil` cannot link drivers for it, and the drivers are taken from your macOS 26 install.
2. macOS **27.2, build 26B123** installed with **NullMoth Liberator Beta 8 or Beta 9** (follow Liberator's own guide). Use Liberator's
   **"apple"** graphics path, not "nvidia" or "test". The driver knows only build 26B123: do not update macOS 27.
3. The OpenCore EFI that boots macOS 27 (Liberator stages its own). It must already boot macOS 27 to the text screen.

**Install (one click)**
1. Boot macOS 26. Make sure the macOS 27 volume and its Data volume are mounted (Disk Utility).
2. Open the DMG, run **RDNA4 macOS 27 Install**, check the disk and EFI it found, click **Install**, enter your password.
3. Restart and boot macOS 27 from the boot menu.

What it does: kernel driver 0.1.158 into the EFI (`Navi48Bringup27.kext`, MinKernel 27.0.0; macOS 26's entry gets MaxKernel 26.99.99)
plus the boot-args macOS 27 needs (`navi48-nativeboot=1 navi48-dp2boot=1 navi48-bootrates=1 navi48-dp2idle=1 navi48-dp2hidpi=1
navi48-dp2hdmi=1 navi48-surfalign=1`); RDNA4FB 0.0.60 + Navi48Accel 0.0.25 linked into macOS 27's auxiliary kernel collection
(kexts already in that collection, e.g. Liberator's NMXAudio, are linked again); the Metal 286 bundle with its macOS 27 executable;
the shader translate service and the application allow-list service on macOS 27. Everything replaced is backed up.

**Liberator updates (e.g. Beta 8 → Beta 9): just update Liberator, nothing else to do.**
- **On macOS 27** (Liberator's own app → Install → restart): Liberator's update replaces the kernel collection and with it the RDNA4
  driver. At the next boot the RDNA4 helper on macOS 27 (`com.rdna4.fix27`) sees that, links the driver in again and **restarts the Mac
  once by itself** (the screen may stay dark until then; pick macOS 27 in the boot menu if it shows). macOS 26 is not needed for this:
  the installer left a private copy of this Mac's macOS 26 link tool on the macOS 27 disk. Log: `/Library/Logs/RDNA4-fix27.log`.
- **On macOS 26**: when a new Liberator is out, a window asks **Update?**; one click downloads it from Liberator's GitHub release,
  checks it and installs it on macOS 27 together with the driver (no password, no file to pick). An update that changes the OpenCore
  setup or the macOS 27 build is refused with a note: that one needs a new package from this repo.
- After booting macOS 26, leave it on for a minute before restarting into macOS 27 (its boot guard must verify the boot).

If macOS 27 itself was updated to another build, nothing is changed and you are told: that build needs a new package from this repo.
Keeper off: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

**Uninstall:** run the installer again and click **Uninstall** (puts back the EFI and macOS 27 files from before the first install).

**Known limits:** no hardware video decoding on macOS 27 yet (videos decode on the CPU); the boot guard of macOS 26 does not exist
there, so the card runs with the firmware's clock settings; Setup Assistant stopped once at the account step on a fresh macOS 27 here; Bluetooth and Wi-Fi depend on your own drivers.

**By hand:** `install/install-27.sh`, `install/efi-27.sh`, `install/uninstall-27.sh` (run with sudo on macOS 26; usage in each file).
Source: the kernel driver is the macOS 26 source at 0.1.158 (one binary for both; macOS 27 build of Info.plist without the two Apple
AMD personalities); the Metal executable is the 0.1.2 Metal source plus `patches/metal-286-macos27.patch`.

### Türkçe
**Gerekenler:** bu PC'de **RDNA4 0.1.2** kurulu ve çalışan macOS 26 (kurucu orada çalışır); **NullMoth Liberator Beta 8 veya Beta 9** ile kurulmuş
**macOS 27.2 (26B123)**, Liberator'ın **"apple"** grafik yolu ile; macOS 27'yi açabilen OpenCore EFI. Sürücü yalnızca 26B123'ü tanır:
macOS 27'yi güncellemeyin.

**Kurulum (tek tık):** macOS 26'yı açın, macOS 27 ve Data birimleri bağlı olsun (Disk İzlencesi). DMG'deki **RDNA4 macOS 27 Install**
uygulamasını açın, bulduğu diski ve EFI'yi kontrol edin, **Install**'a basın, parolanızı girin. Yeniden başlatıp açılış menüsünden
macOS 27'yi seçin. Değiştirilen her şey yedeklenir.

**Liberator güncellemesi (ör. Beta 8 → Beta 9): sadece Liberator'ı güncelleyin, başka bir şey yapmanız gerekmez.**
- **macOS 27'de** (Liberator uygulaması → Install → yeniden başlat): güncelleme çekirdek koleksiyonunu değiştirir ve RDNA4 sürücüsü düşer.
  Sonraki açılışta macOS 27'deki RDNA4 yardımcısı (`com.rdna4.fix27`) bunu görür, sürücüyü yeniden bağlar ve **bilgisayarı kendiliğinden
  bir kez yeniden başlatır** (o ana kadar ekran karanlık kalabilir; açılış menüsü gelirse macOS 27'yi seçin). Bunun için macOS 26 gerekmez:
  kurucu, bu Mac'in macOS 26 bağlama aracının özel bir kopyasını macOS 27 diskine bırakır. Kayıt: `/Library/Logs/RDNA4-fix27.log`.
- **macOS 26'da**: yeni Liberator çıkınca bir pencere **Güncelle?** diye sorar; tek tık Liberator'ın GitHub sürümünden indirir, doğrular ve
  sürücüyle birlikte macOS 27'ye kurar (parola ve dosya seçimi yok). OpenCore ayarlarını veya macOS 27 sürümünü değiştiren bir güncelleme
  kurulmaz ve uyarı verilir: onun için bu depodan yeni paket gerekir.
- macOS 26'yı açtıktan sonra macOS 27'ye geçmeden önce 1 dakika bekleyin (açılış bekçisi açılışı doğrulamalı).

macOS 27'nin kendisi başka bir sürüme güncellendiyse hiçbir şey değişmez ve uyarı verilir: o sürüm için bu depodan yeni paket gerekir. Bekçiyi kapatmak: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

**Kaldırma:** kurucuyu yeniden açıp **Uninstall**'a basın. **Sınırlar:** macOS 27'de donanım video çözme henüz yok; macOS 26'daki açılış
bekçisi orada yok; yeni kurulumda Kurulum Yardımcısı burada bir kez hesap adımında durdu; HDR, VRR ve döndürme 27'de henüz denenmedi; Bluetooth / Wi-Fi kendi sürücülerinize bağlı.

### 中文
**需要：** 本机 macOS 26 已安装并正常运行 **RDNA4 0.1.2**（安装程序在 macOS 26 上运行）；用 **NullMoth Liberator Beta 8 或 Beta 9** 安装的
**macOS 27.2（26B123）**，使用 Liberator 的 **"apple"** 图形路径；能启动 macOS 27 的 OpenCore EFI。驱动只支持 26B123：请勿更新 macOS 27。

**安装（一键）：** 启动 macOS 26，确保 macOS 27 卷及其 Data 卷已装载（磁盘工具）。打开 DMG 中的 **RDNA4 macOS 27 Install**，确认找到的
磁盘和 EFI，点击 **Install** 并输入密码。重启后从启动菜单选择 macOS 27。所有被替换的文件都会备份。

**Liberator 更新（例如 Beta 8 → Beta 9）：只需更新 Liberator，无需其他操作。**
- **在 macOS 27 上**（Liberator 应用 → Install → 重启）：更新会替换内核集合，RDNA4 驱动随之丢失。下次启动时 macOS 27 上的 RDNA4 助手（`com.rdna4.fix27`）会重新链接驱动并**自动重启一次**（在此之前屏幕可能是黑的；如出现启动菜单请选择 macOS 27）。不需要 macOS 26。
- **在 macOS 26 上**：有新的 Liberator 时会弹出窗口询问 **Update?**，点一下即可下载、校验并连同驱动一起安装到 macOS 27。会改变 OpenCore 设置或 macOS 27 版本的更新会被拒绝并提示：需要本仓库的新包。
- 启动 macOS 26 后请等待一分钟再重启进入 macOS 27。

**卸载：** 再次运行安装程序并点击 **Uninstall**。**限制：** macOS 27 上暂无硬件视频解码；没有 macOS 26 的启动守护；全新安装时设置助理曾在
账户步骤停住一次；HDR、VRR 和旋转尚未在 macOS 27 上测试；蓝牙 / Wi-Fi 取决于你自己的驱动。

### License
MIT (see LICENSE). The Metal bundle contains Mesa's RADV (MIT) as in the macOS 26 release. NullMoth Liberator and macOS are not part of
this repository.
