# Contributing

Thanks for helping. This repository is the macOS 27 port of the
[RDNA4 driver](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS): the installer, the macOS 27 patches and the
documents. Changes to the driver itself belong in the main repository first.

## Reports

Use the issue form and fill in the package, the Liberator version, the card and the monitors. A test on another card or another
Liberator beta is very welcome, also when everything works.

## Changes

- **Scripts** (`install/`, `apps27/`, `tools/`): bash, `set -u`, every root step says what it changes and backs it up first.
  Run `tools/lint.sh` before you open a pull request.
- **Driver changes for macOS 27**: change the code under `source/`, then make the patch again so that `patches/` and `source/`
  agree, and run `tools/check-source.sh` (see [BUILDING.md](docs/BUILDING.md)); a change to `install/efi-27.sh` needs `tests/efi-27-test.sh`. Code that only macOS 27 needs must be off on
  macOS 26 (the kernel checks the Darwin version; the Metal code checks the root-owned marker file).
- **Documents**: English first; the Turkish and Chinese parts follow the English one.
- Nothing that comes from a real machine goes into the repository: no EFI `config.plist` with serial numbers, no logs with
  user names, no built binaries.

Every pull request is reviewed by the maintainer (`.github/CODEOWNERS`), and a driver change ships only after it was booted on a
card.
