# Building

The package needs two binaries that are built for macOS 27; everything else is taken from the RDNA4 install on macOS 26.

| Binary | Built from | Goes to |
|---|---|---|
| `Navi48Bringup27.kext` (kernel driver 0.1.160) | `source/kernel/navi48-bringup` | `payload/` of the installer, then `EFI/OC/Kexts/` |
| `Navi48Metal27` (Metal 286, macOS 27 executable) | `source/metal/navi48metal` | `payload/`, then `Navi48Metal.bundle/Contents/MacOS/Navi48Metal` on macOS 27 |

`source/` is the main repo at tag **v0.1.3** with `patches/kernel-0.1.3-to-0.1.160.patch` and
`patches/metal-0.1.3-macos27.patch` applied. `tools/check-source.sh` proves that (CI runs it on every change).

## Kernel driver

Needs the Command Line Tools and [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK). Use a path without spaces:
`make` splits paths at spaces.

```bash
make -C source/kernel/navi48-bringup -j3 all MKSDK=/path/to/MacKernelSDK
cp source/kernel/navi48-bringup/Info-macos27.plist source/kernel/navi48-bringup/build/Navi48Bringup.kext/Contents/Info.plist
codesign --force --sign - source/kernel/navi48-bringup/build/Navi48Bringup.kext
```

`Info-macos27.plist` is the driver's `Info.plist` without the two personalities that name Apple AMD drivers macOS 27 does not
have. Rename the bundle to `Navi48Bringup27.kext` for the payload.

## Metal executable

Needs the Command Line Tools and the Vulkan headers (`vulkan/vulkan_core.h`). The macOS 26 build script
(`source/metal/navi48metal/build.sh`) builds the whole bundle; for macOS 27 only the executable is needed:

```bash
D=source/metal/navi48metal; O=build-metal27; mkdir -p $O
grep -v -e '^#' -e '^$' $D/SOURCES | xargs -P 3 -I{} clang -I/path/to/vulkan/include -arch x86_64 -mmacosx-version-min=12.0 \
  -fobjc-arc -O2 -Wall -Wextra -Werror -DN48_LAZY=1 -DN48_9D=1 -I$D -c $D/{} -o $O/{}.o
clang -arch x86_64 -mmacosx-version-min=12.0 -fobjc-arc -bundle -framework Foundation -framework Metal -framework IOKit \
  -framework IOSurface -o $O/Navi48Metal27 $(grep -v -e '^#' -e '^$' $D/SOURCES | sed "s|^|$O/|; s|$|.o|")
```

The installer seals the bundle ad hoc on the target Mac.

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
