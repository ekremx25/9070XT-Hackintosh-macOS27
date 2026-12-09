# Security

This package puts a kernel driver into the OpenCore EFI that boots macOS 27, links two more drivers into macOS 27's auxiliary
kernel collection, and installs a Metal bundle and root services on macOS 27. This page says what that changes and how to report
a security problem. The driver itself (macOS 26) has its own page:
[SECURITY.md of the main repo](https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS/blob/main/SECURITY.md).

## Reporting a vulnerability

Please do **not** open a public issue for a security problem.

- Use GitHub's private report: this repository's **Security** tab -> **Report a vulnerability**.
- If that button is not there, open an issue that only says you have a security report and asks for a private contact. Do not
  put any details in it.

Please include the package (e.g. `0.1.3`), the Liberator version, your card, and the steps or a proof of concept. Only the
latest package is supported.

## What the installer changes

| Change | Where | Why |
|---|---|---|
| `Navi48Bringup27.kext` (kernel driver), MinKernel 27.0.0; the macOS 26 entry gets MaxKernel 26.99.99 | EFI that boots macOS 27 | macOS 27 has no driver for this GPU |
| Your fan setting copied into the boot-args (`navi48-fan-zero`, `navi48-fan-curve`, `navi48-vcnrt` when it is not 2) | same EFI | macOS 27's kernel cannot read NVRAM at start |
| RDNA4FB + Navi48Accel linked into the auxiliary kernel collection | macOS 27 Data volume | the display and accelerator drivers |
| `Navi48Metal.bundle` with the macOS 27 executable, sealed ad hoc | `/Library/GPUBundles` on macOS 27 | Metal |
| Root services: shader translate service (`com.navi48.translate`), application allow-list (`com.rdna4.apps27`), helper `com.rdna4.fix27` | `/usr/local/navi48`, `/Library/RDNA4/k`, `/Library/LaunchDaemons` on macOS 27 | translation, admission, repair after a Liberator update |
| Marker `/Library/Application Support/Navi48/allow-root-27` (root-owned) | macOS 27 | root setup programs (Language Chooser, Setup Assistant) may use Metal |
| One line in Liberator's `lw-gate.sh` (`N48M_ALLOW=1` for loginwindow and the session) | macOS 27 | the login window and apps use Metal |
| Video plug-in `Navi48AV1Decoder.bundle` | macOS 27 system volume, put there by the helper at boot | AV1 / VP9 in Safari |
| Keeper `com.rdna4.keep27`; optional one-click Liberator update | macOS 26 | puts the driver back; downloads a Liberator release from its GitHub page, checks its SHA-256 against the release's `SHA256SUMS`, and installs it only when its OpenCore and macOS settings match `install/liberator-ref.json` |

Everything replaced is backed up (EFI: next to the config; macOS 27: `<Data>/Library/RDNA4-27-backup/<time>/`), and
**Uninstall** puts it back.

Not changed by this package: SIP, AMFI and the boot-args that Liberator sets. macOS 27 under Liberator runs with
`amfi_get_out_of_my_way=0x1` (Liberator's choice); the ad hoc sealed bundles rely on it. Nothing is sent off your Mac.

## Turning it off

- One boot without the driver: add `navi48bringup=0` to the boot-args in the OpenCore boot menu.
- Everything back: run the installer on macOS 26 and choose **Uninstall**.
- The keeper on macOS 26: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

## Verifying what you install

Every release lists the SHA-256 of its DMG (`SHA256SUMS.txt`). `source/` is checked in CI to be exactly the main repo's tag plus
the two files in `patches/` ([BUILDING.md](docs/BUILDING.md)).
