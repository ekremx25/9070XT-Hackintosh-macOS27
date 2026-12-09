# Building

The package needs two binaries that are built for macOS 27; everything else is taken from the RDNA4 install on macOS 26.

| Binary | Built from | Goes to |
|---|---|---|
| `Navi48Bringup27.kext` (kernel driver 0.1.160) | `source/kernel/navi48-bringup` | `payload/` of the installer, then `EFI/OC/Kexts/` |
| `Navi48Metal27` (Metal 286, macOS 27 executable) | `source/metal/navi48metal` | `payload/`, then `Navi48Metal.bundle/Contents/MacOS/Navi48Metal` on macOS 27 |

`source/` is the main repo at tag **v0.1.3** with `patches/kernel-0.1.3-to-0.1.160.patch` and
`patches/metal-0.1.3-macos27.patch` applied. `tools/check-source.sh` proves that (CI runs it on every change).

## Both binaries with one command

Needs the Command Line Tools with a macOS 26 SDK (`MacOSX26.x.sdk`, for the Metal executable: a macOS 27 SDK adds Metal 4 methods
it does not implement), `python3`, [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) and the Vulkan headers (a folder that
holds `vulkan/vulkan_core.h`). Paths may contain spaces. `METAL_SDK=` names another SDK; `ONLY=kernel` or `ONLY=metal` builds one part.

```bash
MKSDK=/path/to/MacKernelSDK VK_INCLUDE=/path/to/vulkan/include tools/build-payload.sh
```

It writes `payload/Navi48Bringup27.kext` (with `Info-macos27.plist`, sealed ad hoc) and `payload/Navi48Metal27`, and prints their
versions and UUIDs. `Info-macos27.plist` is the driver's `Info.plist` without the two personalities that name Apple AMD drivers
macOS 27 does not have. The installer seals the Metal bundle ad hoc on the target Mac.

The build is not bit for bit the same as a released one (dates, paths and local names differ). To check a release against your own
build, compare the named symbols:

```bash
tools/compare-payload.sh "<DMG>/RDNA4 macOS 27 Install.app/Contents/Resources/Installer/payload/Navi48Metal27" payload/Navi48Metal27
```

A new Metal build has a new UUID: `install/install-27.sh` checks it, so set it there before building a package
(see [Releasing](RELEASE.md)).

## Changing the macOS 27 patches

1. Change the files under `source/`.
2. Make the patch again from a clean copy of the tag, for example for the Metal part:
   `git -C <main clone> archive v0.1.3 metal/navi48metal | tar -x -C a/` and `diff -ru a b > patches/metal-0.1.3-macos27.patch`
   with `b/` holding the changed files at the same paths.
3. Run `tools/check-source.sh` (and `tools/lint.sh`).

## Moving to a newer main-repo release

Set `TAG` in `tools/check-source.sh`, replace `source/` with that tag (without `.github/`), apply both patches (fix them where a
part no longer applies), keep `source/MACOS27.md` and `Info-macos27.plist`, rename the patch files, build, boot macOS 27 and check
the driver, Metal and Safari video before the package is released.
