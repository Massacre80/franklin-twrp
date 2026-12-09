<h1 align="center">TWRP for the Jio JHSD200 (<code>franklin</code>)</h1>

<p align="center">
  TWRP 3.7.1 recovery for the Jio set-top box JHSD200 (Amlogic S905X2 / G12A), the recovery used to install
  <a href="https://github.com/Massacre80/franklin-os">Franklin OS</a>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/TWRP-3.7.1__12-0091EA" alt="TWRP 3.7.1_12">
  <img src="https://img.shields.io/badge/base-twrp--12.1-informational" alt="twrp-12.1">
  <img src="https://img.shields.io/badge/device-JHSD200%20%2F%20franklin-3949AB" alt="JHSD200">
</p>

> [!WARNING]
> **An unlocked box is required.** This TWRP only runs on a JHSD200 whose bootloader has already been unlocked.
> This repository does not cover unlocking.
>
> TWRP can write any partition, and Jio boxes have **no unbrick path**: UART, USB burning and eMMC shorting are all locked.
> **Never flash `vbmeta`, `dtbo`, `bootloader` or `env`**, and never use images from another device. Whatever you
> flash from TWRP's own menus is your responsibility.

## Download

| File | SHA-256 |
|---|---|
| `franklin-twrp-3.7.1_12-20261202.img` | `d6ba93120ffe9d7da9b90561d74147b80a8f66ae1956c1b07de64b5499910f1f` |

Get it from the [Releases](https://github.com/Massacre80/franklin-twrp/releases) page. It is the exact image our own
box has been running as its recovery since 2 December 2026.

## Using it

- **Start TWRP:** unplug the box, hold the **reset button**, plug it back in and keep holding until TWRP appears.
- **Control:** the Jio remote does **not** work in TWRP. Use a USB mouse or keyboard on the box, or `adb` over USB.
- **Backups:** boot, recovery, dtbo, vbmeta, logo, super, param, tee, odm_ext, oem and factory can all be backed up.
  Back up before you flash anything.

To install Franklin OS, follow the [install guide](https://github.com/Massacre80/franklin-os#install). Its ZIP writes
only the `super` partition.

## What works

Used for every Franklin OS install on our box:

| | |
|---|---|
| Display | HDMI output |
| Input | USB mouse or keyboard (the Jio remote does not work) |
| ADB | over USB (`adb shell`, `adb push`, and the `twrp` command) |
| Data | Format Data, mounting `/data`, `/cache` and `/metadata` |
| Installing | ZIPs (`twrp install`), writing `super` |
| Backups | partition images can be read and hashed |

## Build from source

You need a Linux x86-64 machine with about 100 GB free, plus `repo` and `git`.

```sh
git clone https://github.com/Massacre80/franklin-twrp.git
franklin-twrp/scripts/build_twrp.sh ~/twrp
```

The script:
1. Syncs TWRP `twrp-12.1` (the [minimal manifest](https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp)),
   pinned to the exact commits of the release (`manifests/twrp-12.1-franklin.xml`).
2. Copies the device tree to `device/jio/franklin`.
3. Applies two small patches (`patches/`):
   - `bootable_recovery.patch`: removes a double free in `minuitwrp/graphics_drm.cpp` that crash-looped TWRP on this box.
   - `external_magisk-prebuilt.patch`: lets `libresetprop` build for the 32-bit recovery.
4. Builds `omni_franklin-eng` and prints the image's SHA-256.

## Repository layout

| Path | Contents |
|---|---|
| `device/jio/franklin/` | Device tree: `BoardConfig.mk`, fstab, TWRP flags, init, display and remote setup |
| `device/jio/franklin/prebuilt/` | The stock Jio recovery kernel (4.9.269), DTB and recovery DTBO, unmodified (see `SHA256SUMS`) |
| `device/jio/franklin/recovery/root/` | Amlogic `systemcontrol_static` and `remotecfg` (stock binaries) for display and remote, plus diagnostic scripts |
| `patches/` | The two TWRP source patches |
| `manifests/` | Pinned `twrp-12.1` manifest |
| `scripts/build_twrp.sh` | One-command build |

## Credits

- [TeamWin (TWRP)](https://github.com/TeamWin) and the
  [minimal TWRP manifest](https://github.com/minimal-manifest-twrp).
- [AOSP](https://source.android.com/) and [LineageOS](https://github.com/LineageOS).
- The kernel, DTB and Amlogic tools are unmodified copies from the stock Jio recovery and belong to their owners.

## Disclaimer

An unofficial community project, not affiliated with Jio, Amlogic or TeamWin. No warranty: flashing is at your own risk.
