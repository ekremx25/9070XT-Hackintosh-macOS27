# Releasing

How a package (`RDNA4-macOS27-<version>.dmg`) is made. Everything is in this repository except the two binaries, which are built
from `source/`.

## 1. Binaries

```bash
MKSDK=/path/to/MacKernelSDK VK_INCLUDE=/path/to/vulkan/include tools/build-payload.sh
```

When the Metal UUID it prints is new, put it in `install/install-27.sh` (the line that checks `payload/Navi48Metal27`). The kernel
driver's version (`CFBundleVersion`, 0.1.160) is checked by `install/efi-27.sh`, `install/install-27.sh` and `install/keep27.sh`:
change all three when it changes.

## 2. Try it

Install the new payload on a macOS 27 that runs the current package and boot it: the driver must load
(`kextstat | grep Navi48`), both displays must come up at their own modes, `system_profiler SPDisplaysDataType` must show Metal, and
a YouTube video in Safari must play (`ioreg -l | grep VCNServiceLastReply` counts the video sessions). A package is released only
after that.

## 3. Texts

- `dmg/README.txt`: the version line, the date, what changed, the Liberator betas that were checked.
- `CHANGELOG.md`: a section for the version.
- `README.md`: the download line.
- `docs/KNOWN_ISSUES.md` when something is new or no longer an issue (English, Türkçe, 中文).

## 4. The DMG

```bash
tools/lint.sh && tests/efi-27-test.sh && tools/check-source.sh
tools/build-dmg.sh 0.1.4
```

`build/` then holds `RDNA4-macOS27-0.1.4.dmg` and `SHA256SUMS.txt`. The installer app runs on macOS 26: build on macOS 26, or on
macOS 27 give an installer app made on macOS 26 (from the previous DMG):

```bash
APPLET26="/Volumes/RDNA4 macOS 27 0.1.3/RDNA4 macOS 27 Install.app" tools/build-dmg.sh 0.1.4
```

`tools/build-dmg.sh` stops when `payload/Navi48Metal27` is not the build `install/install-27.sh` expects, or when `dmg/README.txt`
names another version.

## 5. Publish

Open the DMG once and check the app is signed (`codesign --verify --deep --strict`) and its `payload/` UUIDs are the tested ones.
Commit the texts, then:

```bash
gh release create v0.1.4 --target main --title "RDNA4 for macOS 27.2 (Golden Gate) - package 0.1.4" \
  --notes-file notes.md build/RDNA4-macOS27-0.1.4.dmg build/SHA256SUMS.txt
```

The notes have an English, a Türkçe and a 中文 part, and name the kernel driver version and the Liberator betas that were checked.
