> ### Support
> **If this project helps you, a small donation would mean a lot: I'd like to buy a plane ticket to spend New Year's with my family. Thank you! 🙂**
>
> **PayPal:** [☕ $5](https://paypal.me/EdenEko/5USD) · [$10](https://paypal.me/EdenEko/10USD) · [$15](https://paypal.me/EdenEko/15USD) · [$20](https://paypal.me/EdenEko/20USD) · [any amount](https://paypal.me/EdenEko)
>
> **USDT (TRC20 / Tron): `TNgv4mS487ehi96rg5TF5Lgij9fbtASXMM`**
>
> **Send USDT on the TRC20 (Tron) network only; funds sent on another network can be lost.**

# RX 9070 XT on macOS 27 "Golden Gate" (Hackintosh)

[![CI](https://github.com/ekremx25/9070XT-Hackintosh-macOS27/actions/workflows/ci.yml/badge.svg)](https://github.com/ekremx25/9070XT-Hackintosh-macOS27/actions/workflows/ci.yml)

The RDNA4 driver ([9070XT-9060XT-Hackintosh-macOS](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS)) on
**macOS 27.2 (build 26B123)** on an x86 PC, on top of [NullMoth Liberator](https://github.com/nullmoth/liberator).

![macOS 27 with an RX 9070 XT](docs/macos27-rx9070xt.jpg)

> **Download:** [Releases](../../releases/latest) → `RDNA4-macOS27-0.1.4.dmg` (kernel driver 0.1.160, built from `source/`). The installer runs on
> macOS 26 with RDNA4 0.1.2 or newer installed.

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

| | macOS 27.2 |
|---|---|
| Metal (desktop, apps, games) | works |
| 4K 160 Hz main monitor + 1080p 165 Hz second monitor (DisplayPort) | works |
| AV1 / VP9 video on the card (YouTube in Safari, also live) | works |
| H.264 / HEVC hardware decoding | not yet (decoded on the CPU) |
| HDR, VRR, rotation, a third display | in the driver, not tried on macOS 27 |
| RX 9060 XT and other boards | not tried on macOS 27 |
| Liberator | Beta 8, Beta 9, Beta 10 |

> **Experimental.** Tested on ONE machine: AMD Ryzen, RX 9070 XT, 4K 160 Hz + 1080p 165 Hz on DisplayPort.
> Keep macOS 26 on another disk or volume: the installer runs there.

## English

1. On **macOS 26** with RDNA4 0.1.2 or newer working, mount the macOS 27 volume and its Data volume (Disk Utility).
2. Open the DMG, run **RDNA4 macOS 27 Install**, check the disk and EFI it found and choose **Install / repair**.
3. Restart into macOS 27. After its first boot quit and reopen Safari once.

Nothing has to be set afterwards. Uninstall: run the installer again and choose **Uninstall**.

| Document | |
|---|---|
| [Install, update, uninstall](docs/INSTALL.md) | what you need, the steps, what the installer changes |
| [Settings](docs/SETTINGS.md) | fan curve, switching a default off |
| [Liberator updates](docs/LIBERATOR-UPDATES.md) | what happens when Liberator is updated |
| [Known issues](docs/KNOWN_ISSUES.md) | what does not work yet, what was not tried |
| [Changelog](CHANGELOG.md) | what changed in each package |
| [Building](docs/BUILDING.md) | how the two macOS 27 binaries are built from `source/` |
| [Releasing](docs/RELEASE.md) | how the DMG and a release are made |
| [Dock fixes](dockfix/README.md) | optional: Dock right-click menus under Liberator (not part of the installer) |
| [Integration](docs/INTEGRATION.md) | for installers that ship the driver (e.g. Liberator) |
| [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) | |

## Türkçe

1. **macOS 26**'da (RDNA4 0.1.2 veya daha yenisi çalışırken) macOS 27 birimini ve Data birimini bağlayın (Disk İzlencesi).
2. DMG'yi açın, **RDNA4 macOS 27 Install**'ı çalıştırın, bulduğu diski ve EFI'yi kontrol edip **Install / repair**'i seçin.
3. macOS 27'yi açın. İlk açılıştan sonra Safari'yi bir kez kapatıp açın.

Sonrasında hiçbir ayar gerekmez. Kaldırma: kurucuyu yeniden açıp **Uninstall**'ı seçin. Ayrıntılar (her belgede Türkçe bölüm
var): [Kurulum](docs/INSTALL.md#türkçe) · [Ayarlar](docs/SETTINGS.md#türkçe) ·
[Liberator güncellemeleri](docs/LIBERATOR-UPDATES.md#türkçe) · [Bilinen sorunlar](docs/KNOWN_ISSUES.md#türkçe) ·
[Değişiklikler](CHANGELOG.md).

## 中文

1. 在已安装并正常运行 RDNA4 0.1.2 或更新版本的 **macOS 26** 上，用“磁盘工具”装载 macOS 27 卷及其 Data 卷。
2. 打开 DMG，运行 **RDNA4 macOS 27 Install**，确认它找到的磁盘和 EFI，选择 **Install / repair**。
3. 重启进入 macOS 27。首次启动后退出并重新打开一次 Safari。

之后无需任何设置。卸载：再次运行安装程序并选择 **Uninstall**。详情（每个文档都有中文部分）：[安装](docs/INSTALL.md#中文) ·
[设置](docs/SETTINGS.md#中文) · [Liberator 更新](docs/LIBERATOR-UPDATES.md#中文) · [已知问题](docs/KNOWN_ISSUES.md#中文)。

## Source code

`source/` is the complete driver source this package is built from: the main repo at tag v0.1.3 with the two macOS 27 patches in
`patches/` applied ([what changed and which binary comes from which folder](source/MACOS27.md)). CI checks on every change that
`source/` is exactly that. Built binaries are not in the repository; they are in the release DMG.

## License

This repository's own files: MIT (see [LICENSE](LICENSE)). `source/` contains third-party code under its own licences (AMD
firmware, Mesa, metal2vulkan (LGPL-3.0), RDNA4FB (BSD-3-Clause) and others): see `source/LICENSES/` and `source/THIRD-PARTY.md`.
NullMoth Liberator and macOS are not part of this repository.
