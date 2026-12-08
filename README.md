# RX 9070 XT on macOS 27 "Golden Gate" (Hackintosh)

The RDNA4 driver ([9070XT-9060XT-Hackintosh-macOS](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS), release 0.1.2)
on **macOS 27.2 (build 26B123)** on an x86 PC, on top of [NullMoth Liberator](https://github.com/nullmoth/liberator) Beta 8 / Beta 9.

![macOS 27 with an RX 9070 XT](docs/macos27-rx9070xt.jpg)

**Download:** [Releases](../../releases/latest) → `RDNA4-macOS27-0.1.3.dmg` (package 0.1.3: kernel driver 0.1.160; it installs on top of RDNA4 0.1.2 on macOS 26)

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

| | macOS 27.2 |
|---|---|
| Metal (desktop, apps, games) | works |
| 4K 160 Hz main monitor + 1080p 165 Hz second monitor (DisplayPort) | works |
| AV1 / VP9 video on the card (YouTube in Safari, also live) | works |
| H.264 / HEVC hardware decoding | not yet (decoded on the CPU) |
| HDR, VRR, rotation | in the driver, not tried on macOS 27 |
| RX 9060 XT and other boards | not tried on macOS 27 |

> **Experimental.** Tested on ONE machine: AMD Ryzen, RX 9070 XT, 4K 160 Hz + 1080p 165 Hz on DisplayPort.
> Keep macOS 26 on another disk / volume: the installer runs there.

## English

### You need
1. **macOS 26 (Tahoe) with RDNA4 0.1.2 installed and working** (from the macOS 26 repo above). The installer runs there: macOS 27's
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

### Settings
Since kernel 0.1.160 nothing has to be set: the switches macOS 27 needs are the driver's defaults, and the installer writes none of
them to the boot-args.

- **Fan.** With no fan setting the driver only reads the fan tables and keeps the card's own fan policy. This works on the card whose
  fan tables the driver knows exactly (the tested RX 9070 XT); other cards still need a fan setting.
- **Your own fan curve.** Set it on macOS 26, for example
  `sudo nvram navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85` (temperature in °C : fan in %; `navi48-fan-zero=0`
  = the fans always turn). The keeper copies it into the boot-args of the macOS 27 EFI, because macOS 27's kernel cannot read NVRAM at
  start. Change it the same way; it is copied again.
- **Switching a default off.** A boot-args entry of the same name wins, e.g. `navi48-nativeboot=0`.

### Liberator updates (e.g. Beta 8 → Beta 9)
Just update Liberator; nothing else to do.

- **On macOS 27** (Liberator's own app → Install → restart): the update replaces the kernel collection and with it the RDNA4 driver.
  At the next boot the RDNA4 helper (`com.rdna4.fix27`) links the driver in again and **restarts the Mac once by itself**. The screen
  may stay dark until then; pick macOS 27 in the boot menu if it shows. macOS 26 is not needed for this. Log:
  `/Library/Logs/RDNA4-fix27.log`.
- **On macOS 26**: when a new Liberator is out, a window asks **Update?** One click downloads it from Liberator's GitHub release,
  checks it and installs it on macOS 27 together with the driver (no password, no file to pick). An update that changes the OpenCore
  setup or the macOS 27 build is refused with a note: that one needs a new package from this repo.
- After booting macOS 26, leave it on for a minute before restarting into macOS 27 (its boot guard must verify the boot).

If macOS 27 itself was updated to another build, nothing is changed and you are told: that build needs a new package from this repo.
Keeper off: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

### Known limits
- H.264 / HEVC hardware decoding is not on macOS 27 yet (AV1 and VP9 are).
- The boot guard of macOS 26 does not exist on macOS 27, so the card runs with the firmware's clock settings.
- Setup Assistant stopped once at the account step on a fresh macOS 27 here.
- Bluetooth and Wi-Fi depend on your own drivers.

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

### What is new
- **Kernel 0.1.160:** the macOS 27 settings are inside the driver (seven display switches and `navi48-vcnrt=2` as defaults; the card's
  own fan policy when there is no fan setting). The boot 160 Hz round and the video engine work with no setting at all.
- **Kernel 0.1.159:** YouTube VP9 / AV1 in Safari on the card (Safari's GPU process at about 5 % of a core with a 4K stream; it was a
  full core), and the display comes up right at boot without switching HiDPI off and on. Cause: macOS 27's kernel cannot read NVRAM at
  start, so the fan setting of macOS 26 was lost there; without a fan policy the boot 160 Hz round stopped, and without that round the
  video engine stayed off.

### Source code and integration
- **`source/`** holds the complete driver source this package is built from: the macOS 26 driver source (main repo, tag v0.1.2) with
  the two macOS 27 patches already applied: kernel driver, RDNA4FB, Navi48Accel, Metal bundle, Mesa patches, shader translator, video
  plug-in, services, tools and all licence texts. What was changed for macOS 27 and which binary comes from which folder:
  [`source/MACOS27.md`](source/MACOS27.md).
- **`patches/`** holds the same two changes as patch files, for reading or for applying to the main repo.
- **[`docs/INTEGRATION.md`](docs/INTEGRATION.md)** is for people who put the driver into their own installer (e.g. Liberator): every
  piece, where it goes on macOS 27, the kernel link command, the settings and what must be set around it.
- **Built binaries** are not in the repository; they are in the release DMG (`…Install.app/Contents/Resources/Installer/payload/`).
- **By hand:** `install/install-27.sh`, `install/efi-27.sh`, `install/uninstall-27.sh` (run with sudo on macOS 26; usage in each file).

## Türkçe

### Gerekenler
1. Bu PC'de **RDNA4 0.1.2 kurulu ve çalışan macOS 26 (Tahoe)**. Kurucu orada çalışır; sürücüler macOS 26 kurulumunuzdan alınır.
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

### Ayarlar
Çekirdek 0.1.160'tan beri hiçbir ayar gerekmez: macOS 27'nin ihtiyaç duyduğu anahtarlar sürücünün varsayılanıdır ve kurucu
boot-args'a anahtar yazmaz.

- **Fan.** Fan ayarı yoksa sürücü fan tablolarını yalnızca okur ve kartın kendi fan düzenini korur. Bu, sürücünün fan tablolarını
  tam tanıdığı kartta (denenen RX 9070 XT) çalışır; diğer kartlarda fan ayarı hâlâ gerekir.
- **Kendi fan eğriniz.** macOS 26'da ayarlayın, örneğin
  `sudo nvram navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85` (sıcaklık °C : fan %; `navi48-fan-zero=0` = fanlar
  hep döner). macOS 27 çekirdeği açılışta NVRAM'ı okuyamadığı için bekçi bu ayarı macOS 27 EFI'sindeki boot-args'a kopyalar.
  Değiştirirseniz yeniden kopyalanır.
- **Bir varsayılanı kapatmak.** Aynı adlı boot-args girdisi önceliklidir, ör. `navi48-nativeboot=0`.

### Liberator güncellemesi (ör. Beta 8 → Beta 9)
Sadece Liberator'ı güncelleyin; başka bir şey yapmanız gerekmez.

- **macOS 27'de** (Liberator uygulaması → Install → yeniden başlat): güncelleme çekirdek koleksiyonunu değiştirir ve RDNA4 sürücüsü
  düşer. Sonraki açılışta RDNA4 yardımcısı (`com.rdna4.fix27`) sürücüyü yeniden bağlar ve **bilgisayarı kendiliğinden bir kez
  yeniden başlatır**. O ana kadar ekran karanlık kalabilir; açılış menüsü gelirse macOS 27'yi seçin. Bunun için macOS 26 gerekmez.
  Kayıt: `/Library/Logs/RDNA4-fix27.log`.
- **macOS 26'da**: yeni Liberator çıkınca bir pencere **Güncelle?** diye sorar. Tek tık Liberator'ın GitHub sürümünden indirir,
  doğrular ve sürücüyle birlikte macOS 27'ye kurar (parola ve dosya seçimi yok). OpenCore ayarlarını veya macOS 27 sürümünü
  değiştiren bir güncelleme kurulmaz ve uyarı verilir: onun için bu depodan yeni paket gerekir.
- macOS 26'yı açtıktan sonra macOS 27'ye geçmeden önce 1 dakika bekleyin (açılış bekçisi açılışı doğrulamalı).

macOS 27'nin kendisi başka bir sürüme güncellendiyse hiçbir şey değişmez ve uyarı verilir: o sürüm için bu depodan yeni paket gerekir.
Bekçiyi kapatmak: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

### Bilinen sınırlar
- macOS 27'de H.264 / HEVC donanım çözme henüz yok (AV1 ve VP9 var).
- macOS 26'daki açılış bekçisi macOS 27'de yok; kart, firmware'in saat ayarlarıyla çalışır.
- Yeni kurulumda Kurulum Yardımcısı burada bir kez hesap adımında durdu.
- HDR, VRR ve döndürme macOS 27'de henüz denenmedi.
- Bluetooth ve Wi-Fi kendi sürücülerinize bağlıdır.

### Yenilikler
- **Çekirdek 0.1.160:** macOS 27 ayarları sürücünün içinde (yedi ekran anahtarı ve `navi48-vcnrt=2` varsayılan; fan ayarı yoksa
  kartın kendi fan düzeni). Açılıştaki 160 Hz turu ve video motoru hiçbir ayar olmadan çalışır.
- **Çekirdek 0.1.159:** Safari'de YouTube VP9 / AV1 ekran kartında çözülür (4K yayında Safari'nin GPU süreci tam bir çekirdekten
  ~%5'e iner) ve açılışta görüntü HiDPI'ı kapatıp açmadan düzgün gelir. Sebep: macOS 27 çekirdeği açılışta NVRAM'ı okuyamıyor,
  macOS 26'daki fan ayarı orada kayboluyordu; fan düzeni olmayınca açılıştaki 160 Hz turu duruyor, o tur olmayınca da video motoru
  kapalı kalıyordu.

### Kaynak kod ve entegrasyon
- **`source/`** klasöründe bu paketin derlendiği sürücü kaynağının tamamı var: macOS 26 sürücü kaynağı (ana depo, v0.1.2 etiketi) ve
  üzerine uygulanmış iki macOS 27 yaması: çekirdek sürücüsü, RDNA4FB, Navi48Accel, Metal paketi, Mesa yamaları, shader çevirici, video
  eklentisi, servisler, araçlar ve tüm lisans metinleri. macOS 27 için neyin değiştiği ve hangi dosyanın hangi klasörden derlendiği:
  [`source/MACOS27.md`](source/MACOS27.md).
- **`patches/`** aynı iki değişikliği yama dosyası olarak içerir.
- **[`docs/INTEGRATION.md`](docs/INTEGRATION.md)** (İngilizce), sürücüyü kendi kurucusuna koymak isteyenler içindir (ör. Liberator):
  her parça, macOS 27'de nereye gittiği, çekirdek bağlama komutu, ayarlar ve çevresinde yapılması gerekenler.
- **Derlenmiş dosyalar** depoda değil, sürüm DMG'sinin içindedir (`…Install.app/Contents/Resources/Installer/payload/`).

## 中文

### 需要
1. 本机 **macOS 26 (Tahoe) 已安装并正常运行 RDNA4 0.1.2**。安装程序在 macOS 26 上运行，驱动取自你的 macOS 26 安装。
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

### 设置
自内核 0.1.160 起无需任何设置：macOS 27 所需的开关是驱动的默认值，安装程序不再向 boot-args 写入开关。

- **风扇。** 没有风扇设置时，驱动只读取风扇表并保留显卡自身的风扇策略。这适用于驱动完全识别其风扇表的显卡（已测试的
  RX 9070 XT）；其他显卡仍需风扇设置。
- **自定义风扇曲线。** 在 macOS 26 上设置，例如
  `sudo nvram navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85`（温度 °C : 风扇 %；`navi48-fan-zero=0` = 风扇始终转动）。
  macOS 27 内核启动时读不到 NVRAM，所以守护程序会把它复制到 macOS 27 EFI 的 boot-args；修改后会再次复制。
- **关闭某个默认值。** 同名的 boot-args 条目优先，例如 `navi48-nativeboot=0`。

### Liberator 更新（例如 Beta 8 → Beta 9）
只需更新 Liberator，无需其他操作。

- **在 macOS 27 上**（Liberator 应用 → Install → 重启）：更新会替换内核集合，RDNA4 驱动随之丢失。下次启动时 RDNA4 助手
  （`com.rdna4.fix27`）会重新链接驱动并**自动重启一次**。在此之前屏幕可能是黑的；如出现启动菜单请选择 macOS 27。不需要 macOS 26。
  日志：`/Library/Logs/RDNA4-fix27.log`。
- **在 macOS 26 上**：有新的 Liberator 时会弹出窗口询问 **Update?**，点一下即可下载、校验并连同驱动一起安装到 macOS 27。
  会改变 OpenCore 设置或 macOS 27 版本的更新会被拒绝并提示：需要本仓库的新包。
- 启动 macOS 26 后请等待一分钟再重启进入 macOS 27。

如果 macOS 27 本身被更新到其他版本，不会做任何更改并给出提示：该版本需要本仓库的新包。
关闭守护程序：`sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`。

### 已知限制
- macOS 27 上暂无 H.264 / HEVC 硬件解码（AV1 和 VP9 已支持）。
- macOS 27 上没有 macOS 26 的启动守护，显卡使用固件的时钟设置运行。
- 全新安装时设置助理曾在账户步骤停住一次。
- HDR、VRR 和旋转尚未在 macOS 27 上测试。
- 蓝牙和 Wi-Fi 取决于你自己的驱动。

### 更新内容
- **内核 0.1.160：** macOS 27 所需的设置已内置于驱动（七个显示开关和 `navi48-vcnrt=2` 为默认值；没有风扇设置时保留显卡自身的
  风扇策略）。开机 160 Hz 流程和视频引擎无需任何设置即可工作。
- **内核 0.1.159：** Safari 中 YouTube 的 VP9 / AV1 视频由显卡解码（4K 直播时 Safari 的 GPU 进程约占一个核心的 5%，之前是整个核心），
  开机画面无需切换 HiDPI 即正常。原因：macOS 27 内核启动时读不到 NVRAM，macOS 26 的风扇设置因此丢失；没有风扇策略，开机 160 Hz
  流程会中止，视频引擎也就不会开启。

### 源代码与集成
- **`source/`** 包含构建本包所用的完整驱动源代码：macOS 26 驱动源代码（主仓库，标签 v0.1.2）并已应用两个 macOS 27 补丁：内核驱动、
  RDNA4FB、Navi48Accel、Metal 包、Mesa 补丁、着色器转换器、视频插件、服务、工具以及全部许可证文本。macOS 27 改了什么、哪个文件由哪个
  目录构建：[`source/MACOS27.md`](source/MACOS27.md)。
- **`patches/`** 以补丁文件形式包含同样的两处改动。
- **[`docs/INTEGRATION.md`](docs/INTEGRATION.md)**（英文）面向想把驱动放进自己安装程序的人（例如 Liberator）：每个组件、它在 macOS 27 上
  的位置、内核链接命令、设置以及周边需要的改动。
- **已编译的文件**不在仓库中，而在发布的 DMG 里（`…Install.app/Contents/Resources/Installer/payload/`）。

## License
This repository's own files: MIT (see LICENSE). `source/` contains third-party code under its own licences (AMD firmware, Mesa,
metal2vulkan (LGPL-3.0), RDNA4FB (BSD-3-Clause) and others): see `source/LICENSES/` and `source/THIRD-PARTY.md`. NullMoth Liberator
and macOS are not part of this repository.
