# Source of the macOS 27 package

This folder is a copy of the macOS 26 driver source,
[9070XT-9060XT-Hackintosh-macOS](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS) at tag **v0.1.3** (without its
`.github/` folder), **with the two macOS 27 patches of this repository already applied**. Nothing else was changed.
`../tools/check-source.sh` checks that on every change. `README.md` and `docs/` in this folder are that repository's documents.

| Changed for macOS 27 | Patch (in `../patches/`, apply in this folder with `patch -p1`) | What it does |
|---|---|---|
| `kernel/navi48-bringup/src/Navi48Bringup.cpp`, `src/amd/kernel_smu_zero_rpm_probe.inc`, `src/amd/amdgpu_smu.h`, `Info.plist` | `kernel-0.1.3-to-0.1.160.patch` | Kernel driver 0.1.158 → 0.1.160. On macOS 27 only: the switches it needs are defaults (`nb_os27_default`), text switches are read from the boot-args, and with no fan request the fan tables are read only and the firmware's fan policy is kept. macOS 26 behaviour is unchanged. |
| `metal/navi48metal/Navi48Core.m`, `Navi48Pipelines.m`, `Navi48PipelineStates.m`, `Navi48InternalPipelines.h` | `metal-0.1.3-macos27.patch` | Metal 286 for macOS 27: a root process is admitted when the root-owned marker `/Library/Application Support/Navi48/allow-root-27` exists (Language Chooser, Setup Assistant) and waits for the translate service on a shader miss; WindowServer translates stages with linked functions in process (custom effects). Darwin 27 and the marker only. |
| `kernel/navi48-bringup/Info-macos27.plist` (added) | - | The Info.plist of `Navi48Bringup27.kext`: the patched `Info.plist` without the personalities `Navi48AppleAccelExperiment` and `Navi48AppleHWServices` (they name Apple AMD drivers that macOS 27 does not have). |

**Build state (9 Dec 2026).** The binaries in package 0.1.3 were built from the earlier base (tag v0.1.2 with the same changes).
Both were built again from this folder: the kernel driver 0.1.160 (UUID `3A8F68C8-0398-3438-B574-0EB152A0148E`) and the Metal
executable (UUID `FAE1894E-DC45-3F35-A7BA-F55157FE751A`) have the same functions and macOS 27 code as before; the differences are
names the compiler gives to code across the new file borders. These two builds were booted on macOS 27 (Liberator Beta 10) on
9 Dec 2026 and are the ones the installer expects (`install/install-27.sh` checks the Metal UUID).

## Which binary comes from which folder

| Binary on macOS 27 | Version | Source here |
|---|---|---|
| `Navi48Bringup27.kext` (EFI) | 0.1.160 | `kernel/navi48-bringup` (+ `kernel/dcn41`, `dml`, `shadercache`, `xlat12`), bundle Info.plist = `Info-macos27.plist` |
| `RDNA4FB.kext` | 0.0.60 | `framebuffer/rdna4fb` |
| `Navi48Accel.kext` | 0.0.25 | `accel/navi48accel` |
| `Navi48Metal.bundle/Contents/MacOS/Navi48Metal` | 286 (macOS 27 build) | `metal/navi48metal` |
| `Navi48Metal.bundle/Contents/Resources/libvulkan_radeon.dylib` | from the macOS 26 install | Mesa RADV + `mesa/` |
| `libn48xlate.dylib` (Metal bundle and `/usr/local/navi48`) | from the macOS 26 install | `translator/metal2vulkan` |
| `/usr/local/navi48` (translate service, application allow-list) | from the macOS 26 install | `services/` |
| `Navi48AV1Decoder.bundle` (AV1 + VP9 in Safari) | from the macOS 26 install | `video/vtav1`, `video/va-bridge` |

Build: [`../docs/BUILDING.md`](../docs/BUILDING.md).

Licences: `LICENSE`, `LICENSES/` and `THIRD-PARTY.md` in this folder (AMD firmware, Mesa, metal2vulkan (LGPL), RDNA4FB and the others).
