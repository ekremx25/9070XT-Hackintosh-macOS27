# Source of the macOS 27 package

This folder is a copy of the macOS 26 driver source,
[9070XT-9060XT-Hackintosh-macOS](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS) at tag **v0.1.2**
(commit `796b552` differs from the tag only in the README), **with the two macOS 27 patches of this repository already applied**.
Nothing else was changed. `README.md` in this folder is that repository's README: its components table and "Building (developers)"
section describe every folder here.

| Changed for macOS 27 | Patch (in `../patches/`) | What it does |
|---|---|---|
| `kernel/navi48-bringup/src/Navi48Bringup.cpp`, `src/amd/kernel_smu_zero_rpm_probe.inc`, `src/amd/amdgpu_smu.h`, `Info.plist` | `kernel-0.1.158-to-0.1.160.patch` (apply in `kernel/` with `patch -p0`) | Kernel driver 0.1.158 → 0.1.160. On macOS 27 only: the switches it needs are defaults (`nb_os27_default`), text switches are read from the boot-args, and with no fan request the fan tables are read only and the firmware's fan policy is kept. macOS 26 behaviour is unchanged. |
| `metal/navi48metal/Navi48Device.m` | `metal-286-macos27.patch` (apply in `metal/navi48metal/` with `patch -p3`) | Metal 286 for macOS 27: a root process is admitted when the root-owned marker `/Library/Application Support/Navi48/allow-root-27` exists (Language Chooser, Setup Assistant), and such a process waits for the translate service on a shader miss. |
| `kernel/navi48-bringup/Info-macos27.plist` (added) | - | The Info.plist of `Navi48Bringup27.kext`: the patched `Info.plist` without the personalities `Navi48AppleAccelExperiment` and `Navi48AppleHWServices` (they name Apple AMD kexts that macOS 27 does not have). |

Checked on 8 Dec 2026: `kernel/` here is file for file the tree that built the shipped `Navi48Bringup27.kext` 0.1.160
(UUID `2F3A577C-2DD8-35DA-961F-B77E54E06D93`), and `metal/navi48metal/Navi48Device.m` is the file that built the shipped macOS 27
Metal executable (UUID `1BF996E6-01AE-3B18-9D91-908CB67188AF`).

## Which binary comes from which folder

| Binary on macOS 27 | Version | Source here |
|---|---|---|
| `Navi48Bringup27.kext` (EFI) | 0.1.160 | `kernel/navi48-bringup` (+ `kernel/dcn41`, `dml`, `shadercache`, `xlat12`), bundle Info.plist = `Info-macos27.plist` |
| `RDNA4FB.kext` | 0.0.60 | `framebuffer/rdna4fb` |
| `Navi48Accel.kext` | 0.0.25 | `accel/navi48accel` |
| `Navi48Metal.bundle/Contents/MacOS/Navi48Metal` | 286 (macOS 27 build) | `metal/navi48metal` |
| `Navi48Metal.bundle/Contents/Resources/libvulkan_radeon.dylib` | as 0.1.2 | Mesa RADV + `mesa/` |
| `libn48xlate.dylib` (Metal bundle and `/usr/local/navi48`) | as 0.1.2 | `translator/metal2vulkan` |
| `/usr/local/navi48` (translate service, application allow-list) | as 0.1.2 | `services/` |
| `Navi48AV1Decoder.bundle` (AV1 + VP9 in Safari) | as 0.1.2 | `video/vtav1`, `video/va-bridge` |

Build: as in `README.md` here ("Building (developers)"). The kernel driver, for example:
`make -C kernel/navi48-bringup all BUILD=build MKSDK=/path/to/MacKernelSDK`, then replace the bundle's Info.plist with
`Info-macos27.plist` and seal it (`codesign --force --sign -`).

Licences: `LICENSE`, `LICENSES/` and `THIRD-PARTY.md` in this folder (AMD firmware, Mesa, metal2vulkan (LGPL), RDNA4FB and the others).
