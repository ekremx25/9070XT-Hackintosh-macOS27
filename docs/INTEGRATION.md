# Integrating the RDNA4 driver into a macOS 27 install

For people who want to put this driver into their own installer (for example NullMoth Liberator) instead of running this
repository's installer. It lists every piece, where it goes on macOS 27, where it comes from and what else has to be done.
The reference is the installer itself: `install/install-27.sh` (Data volume), `install/efi-27.sh` (EFI), `install/fix27.sh` (helper on
macOS 27), `install/uninstall-27.sh`.

## Limits to know first
- Only **macOS 27.2, build 26B123**. The installer, the keeper and the helper all refuse another build.
- Tested on ONE machine (AMD Ryzen, RX 9070 XT, 4K 160 Hz + 1080p 165 Hz on DisplayPort) on Liberator Beta 8 / Beta 9, graphics path
  **"apple"**.
- The bundles are sealed ad hoc; macOS 27 here runs with `amfi_get_out_of_my_way=0x1`.
- H.264 / HEVC hardware decoding is not ported (AV1 and VP9 are).
- Without a fan setting the driver keeps the card's own fan policy only on the card whose fan tables it knows exactly; on other
  cards a fan setting is needed (see "Settings").

## Where the binaries are
- **Source:** `source/` (the macOS 26 driver source at tag v0.1.3 with the macOS 27 patches applied; see `source/MACOS27.md` and [BUILDING.md](BUILDING.md)).
- **Built for macOS 27:** in the release DMG, `RDNA4 macOS 27 Install.app/Contents/Resources/Installer/payload/`:
  `Navi48Bringup27.kext` (kernel driver 0.1.160) and `Navi48Metal27` (the Metal 286 executable for macOS 27).
- **Taken from a macOS 26 install of RDNA4 (0.1.2 or newer)** by this installer (same binaries as on macOS 26; releases of
  [9070XT-9060XT-Hackintosh-macOS](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS/releases)): `RDNA4FB.kext`,
  `Navi48Accel.kext`, `Navi48Metal.bundle` (its resources), `/usr/local/navi48`, `Navi48AV1Decoder.bundle`.
  An installer that does not want a macOS 26 install has to ship these itself (from that release or built from `source/`).

## The pieces

| # | Piece | Where on macOS 27 | From |
|---|---|---|---|
| 1 | `Navi48Bringup27.kext` 0.1.160 | `EFI/OC/Kexts/`, injected by OpenCore | payload |
| 2 | `RDNA4FB.kext` 0.0.60 + `Navi48Accel.kext` 0.0.25 | linked into `<Data>/Library/KernelCollections/AuxiliaryKernelExtensions.kc` | macOS 26 `/Library/Extensions` |
| 3 | `Navi48Metal.bundle` 286 | `<Data>/Library/GPUBundles/Navi48Metal.bundle` | macOS 26 `/Library/GPUBundles` + payload `Navi48Metal27` as `Contents/MacOS/Navi48Metal`, sealed ad hoc |
| 4 | Shader translate service | `<Data>/usr/local/navi48/` + `LaunchDaemons/com.navi48.translate.plist` | macOS 26 `/usr/local/navi48` + `services/` |
| 5 | Application allow-list service | `<Data>/usr/local/navi48/apps/` + `LaunchDaemons/com.rdna4.apps27.plist` | `apps27/` + `n48appallow` from macOS 26 |
| 6 | Video plug-in `Navi48AV1Decoder.bundle` | `/System/Library/Video/Plug-Ins/` on the macOS 27 **system** volume | macOS 26 `/System/Library/Video/Plug-Ins` |
| 7 | Helper `com.rdna4.fix27` | `<Data>/Library/RDNA4/k/` + `LaunchDaemons/com.rdna4.fix27.plist` | `install/fix27.sh`, `services/` |

### 1. Kernel driver in the EFI (`install/efi-27.sh`)
- `config.plist` → `Kernel > Add`: `BundlePath Navi48Bringup27.kext`, `ExecutablePath Contents/MacOS/Navi48Bringup`,
  `PlistPath Contents/Info.plist`, `MinKernel 27.0.0`, `Arch Any`, enabled.
- If the same EFI also boots macOS 26 with `Navi48Bringup.kext`, that entry needs `MaxKernel 26.99.99`: only one of the two may load.
- **No boot-args are needed** (see "Settings").

### 2. RDNA4FB + Navi48Accel in the auxiliary kernel collection
macOS 27's own `kmutil` cannot build this (Intel) collection; the installer links with macOS 26's:

```
kmutil create -n aux --allow-missing-kdk --kernel "<27>/System/Library/Kernels/kernel" \
  -B "<27>/System/Library/KernelCollections/BootKernelExtensions.kc" \
  -S "<27>/System/Library/KernelCollections/SystemKernelExtensions.kc" \
  --repository <folder with the kexts> --explicit-only -b com.hackintosh.RDNA4FB -b com.navi48.accelprobe [-b <others>] -A aux.kc
```

- The new collection **replaces** the one on the Data volume, so every other kext that was in it (Liberator's NMXAudio, ...) is linked
  again; `com.apple.*` entries a Liberator graphics install put there are left out.
- The file is placed as `root:wheel`, mode 744.

### 3. Metal bundle
- The macOS 26 bundle with `Contents/MacOS/Navi48Metal` replaced by payload `Navi48Metal27`, `root:wheel`, no extended attributes,
  sealed with `codesign --force --sign -`.
- Next to it two empty marker files (`root:wheel`, 644): `Navi48Metal.metal4-family`, `Navi48Metal.metal4-on`.
- Marker `/Library/Application Support/Navi48/allow-root-27` (empty, owned by root): root processes (Language Chooser, Setup Assistant)
  get the Metal device.

### 4. + 5. Services
- `/usr/local/navi48/`: `pc-translate.py`, `pc-translate.sh`, `n48-translate-one`, `n48-translate.sb`, `spirv-val`, `python/`,
  `libn48xlate.dylib` (the copy from the Metal bundle's Resources, mode 755), `apps/n48appallow`, and from this repository
  `apps/n48apps27.sh` + `apps/names27.txt`; all `root:wheel`.
- LaunchDaemons `com.navi48.translate.plist` (the macOS 27 one from `services/`: without sandbox) and `com.rdna4.apps27.plist`
  (`root:wheel`, 644).
- `/private/var/tmp/n48m-spv` and `/private/var/tmp/n48m-translate-state` (owner `nobody:wheel`; the macOS 26 shader cache is copied
  in as a seed), and the empty marker `/private/var/tmp/n48m-noshadow` (root).

### What must be set in the system around it
- **Liberator's `lw-gate.sh`** (`<Data>/Library/NullMoth/bringup/lw-gate.sh`): `start_loginwindow()` must export `N48M_ALLOW=1` and
  run `launchctl setenv N48M_ALLOW 1` before it starts loginwindow, so loginwindow and every app of the session get the Metal device.
  Without it some apps draw blank windows.
- **CoreDisplay:** the key `useIOP_onAMD` in `<Data>/Library/Preferences/com.apple.CoreDisplay.plist` (written by some Liberator
  graphics paths) must be removed: the display path needs IOPresentment.

### 6. Video plug-in
The system volume is made writable on macOS 27 (`mount -uw /`) and the bundle is copied to `/System/Library/Video/Plug-Ins/`
(`install/fix27.sh` does it at boot when the bundle is missing or different). Safari has to be quit and opened once afterwards.

### 7. Helper on macOS 27 (`com.rdna4.fix27`, every boot)
After a Liberator update made on macOS 27 itself the auxiliary collection is Liberator's again. The helper then links RDNA4FB +
Navi48Accel (and the other non-Apple kexts) in again and restarts once, puts back the `lw-gate.sh` line, removes `useIOP_onAMD` and
places the video plug-in. For the link it uses a private copy of macOS 26's `kmutil` + collection builder in `/Library/RDNA4/k`, made
by `install-27.sh` with Liberator's own `ggmacho` tool. Off: `touch /Library/RDNA4/k/off`. Log: `/Library/Logs/RDNA4-fix27.log`.
An installer that links the driver itself on every update does not need this part.

## Settings
Since kernel 0.1.160 the driver needs no switch on macOS 27. Its kernel cannot read NVRAM while the driver starts, so there:
- these are the **defaults**: `navi48-nativeboot=1 navi48-dp2boot=1 navi48-bootrates=1 navi48-dp2idle=1 navi48-dp2hidpi=1
  navi48-dp2hdmi=1 navi48-surfalign=1 navi48-vcnrt=2`;
- a **boot-args entry of the same name wins** (`navi48-nativeboot=0` switches the desktop path off);
- with no fan request the fan tables are only read and the firmware's fan policy is kept (off: `navi48-zero-rpm-probe=0`);
- an own fan setting goes into the boot-args as text: `navi48-fan-zero=0|1` and `navi48-fan-curve=<°C>:<%>,...`, for example
  `navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85`. This installer copies them from macOS 26's NVRAM.

The boot 160 Hz round needs a fan policy, and the video engine needs that round; with neither a known card nor a fan setting the
display can come up wrong at boot and video decodes on the CPU.

## What this repository's installer adds on macOS 26
A keeper (`com.rdna4.keep27`, kit in `/Library/Application Support/RDNA4-27/`) that installs the driver again when something replaced
it and offers Liberator updates (`install/keep27.sh`, `libcheck27.sh`, `liberator-update.sh`). Not needed when another installer owns
the driver.

## Undo
`install/uninstall-27.sh "<Data volume>"` puts back the oldest backup in `<Data>/Library/RDNA4-27-backup/`;
`install/efi-27.sh <EFI> --undo` puts back the EFI.
