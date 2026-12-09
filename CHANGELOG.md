# Changelog

What changed for users in each package of the macOS 27 port. Downloads and the full notes are on the
[Releases](https://github.com/ekremx25/9070XT-Hackintosh-macOS27/releases) page. The driver itself (macOS 26) has its own
[changelog](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS/blob/main/CHANGELOG.md).

## Unreleased

- **Reproducible from the repository:** `tools/build-payload.sh` builds both macOS 27 binaries from `source/`, `tools/build-dmg.sh` the
  DMG (its readme is `dmg/README.txt`), `tools/compare-payload.sh` compares a release with your own build; steps in `docs/RELEASE.md`.
- **Tests:** `tests/efi-27-test.sh` runs `install/efi-27.sh` on a made-up EFI (add, run again, `--undo`); CI runs it on every change.
- Dependabot for the GitHub Actions, `.editorconfig`.
- **Dock fixes** (`dockfix/`, optional, not in the installer): the Dock route that makes Dock right-click menus open under
  Liberator, and DockMenuFix that places them above the icon.

## 0.1.4 (2026-12-09)

- **Source on the main repo's 0.1.3.** `source/` is now the main repo at tag `v0.1.3` (sources split into smaller files) with the
  macOS 27 patches applied. The patches were moved to the new files: `patches/kernel-0.1.3-to-0.1.160.patch` and
  `patches/metal-0.1.3-macos27.patch`; they apply to a clean `v0.1.3` with `patch -p1` from its top folder.
- **Repository:** the README is a short front page; install, settings, Liberator updates, known issues and building are in
  `docs/`. A CI run checks the scripts and that `source/` is exactly `v0.1.3` plus the two patches.
- **Built from the new source.** The package's kernel driver (0.1.160) and Metal executable are now built from `source/` (v0.1.3 +
  patches) and run on macOS 27 with the v0.1.3 Metal resources of macOS 26: boot 160 Hz round, both displays, fan curve, video engine.
- **Liberator Beta 10:** checked (it changes only the a2x interpreter). The macOS 26 update check now tells Beta 9 from Beta 10 by the
  interpreter's checksum (the launcher is the same in both, so it would have asked "Update?" again after every update).

**Türkçe:** `source/` artık ana deponun `v0.1.3` etiketi (küçük dosyalara bölünmüş kaynak) ve üzerine uygulanmış macOS 27 yamaları.
Yamalar yeni dosyalara taşındı (`patches/kernel-0.1.3-to-0.1.160.patch`, `patches/metal-0.1.3-macos27.patch`). README kısa bir
ön sayfa oldu, ayrıntılar `docs/` altında. CI betikleri ve `source/`'un tam olarak `v0.1.3` + iki yama olduğunu denetler.
Paketin çekirdek sürücüsü ve Metal dosyası artık `source/`'tan derleniyor ve macOS 27'de çalışıyor. Liberator Beta 10 denendi
(yalnızca yorumlayıcıyı değiştiriyor); macOS 26'daki güncelleme denetimi Beta 9 ile Beta 10'u artık yorumlayıcının özetinden ayırt ediyor.

## 0.1.3 (2026-12-08)

**Kernel driver 0.1.160: the macOS 27 settings are inside the driver.** The seven display switches and `navi48-vcnrt=2` are
defaults on macOS 27, and with no fan setting the driver keeps the card's own fan policy, so the boot 160 Hz round and the video
engine work with no setting at all. The installer no longer writes switches to the boot-args; only your own fan setting is copied.

**Türkçe:** **Çekirdek sürücüsü 0.1.160: macOS 27 ayarları sürücünün içinde.** Yedi ekran anahtarı ve `navi48-vcnrt=2` macOS 27'de
varsayılan; fan ayarı yoksa sürücü kartın kendi fan düzenini korur. Açılıştaki 160 Hz turu ve video motoru hiçbir ayar olmadan
çalışır. Kurucu boot-args'a artık anahtar yazmaz; yalnızca sizin fan ayarınız kopyalanır.

## 0.1.2 (2026-12-08)

The RDNA4 driver 0.1.2 on macOS 27.2 (build 26B123) on top of NullMoth Liberator Beta 8 / Beta 9: one-click installer run from
macOS 26, the keeper on macOS 26, the self-repair helper on macOS 27 after a Liberator update, one-click Liberator update from
macOS 26. Kernel 0.1.159 in the rebuilt DMG: YouTube VP9 / AV1 in Safari on the card, the display right at boot.

**Türkçe:** RDNA4 0.1.2 sürücüsü, NullMoth Liberator Beta 8 / Beta 9 üzerinde macOS 27.2'de (26B123): macOS 26'dan çalışan tek
tıkla kurucu, macOS 26'daki bekçi, Liberator güncellemesinden sonra macOS 27'de kendini onaran yardımcı, macOS 26'dan tek tıkla
Liberator güncellemesi. Yeniden derlenen DMG'de çekirdek 0.1.159: Safari'de YouTube VP9 / AV1 ekran kartında, açılışta düzgün görüntü.
