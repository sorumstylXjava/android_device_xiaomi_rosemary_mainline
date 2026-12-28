# Xiaomi rosemary mainline device tree

Mainline Linux 7.3.4 + mainline/common Android 17 (PixelOS)
port for POCO M5s / Redmi Note 10S (`rosemary`, MT6785).

## Layout

- `prebuilt-kernel/`: `Image.gz`, `dtb/mt6785-xiaomi-rosemary.dtb`, 152 flat
  `.ko` modules, kernel `config`, `kernelrelease.txt`, `SHA256SUMS`.
  Kernel release `7.3.4-mt6785-g2fe05c4ad3a0`, built by GitHub Actions run
  `52194171311` from kernel commit `2fe05c4ad` (includes Android compat
  patches: fs_struct v7.3 fix, USB configfs uevent, memfd-ashmem-shim).
- `configs/modprobe/modules.load.normal`: all 152 packaged module basenames in
  `modules.order` order; `dlkm_loader_mainline` loads them from
  `/vendor/lib/modules/modules.load`.
- `configs/init/init.rosemary.rc`: imported as `/vendor/etc/init/hw/init.mt6785.rc`
  and `init.rosemary.rc`; imports `init.mainline.rc`, mounts fstab, starts
  `boot_log`.
- `configs/init/init.recovery.rosemary.rc`: installed as recovery
  `init.recovery.mt6785.rc` and `init.recovery.rosemary.rc`.
- `configs/init/ueventd.mt6785.rc`: installed as `/vendor/etc/ueventd.mt6785.rc`
  and `ueventd.rosemary.rc`.
- `configs/fstab/fstab.mt6785`: LineageOS rosemary fstab adapted for mainline
  (dynamic partitions, `md_udc` metadata, f2fs userdata, zram 50%; no `dtbo`
  entry and no `zram_backingdev_size`). Installed as vendor `fstab.mt6785`/
  `fstab.rosemary` and ramdisk `.ramdisk` variants.
- `configs/audio/ucm2/`: UCM2 profile for the `mt6785_mt6359` card (PCM 0
  playback / PCM 1 capture, `Headphone Jack` kcontrol).
- `rosemary/BoardConfig.mk`: nested wrapper so AOSP `board_config.mk` finds
  this tree while `PRODUCT_DEVICE := rosemary`.
- `local_manifests/rosemary_mainline.xml`: repo manifest additions for the
  mainline common stack and dependencies plus device/vendor projects.

## Building

After syncing PixelOS (`android_manifest` branch `seventeen-qpr2`) with the
local manifest (which fetches device/vendor and the mainline dependencies):

```bash
source build/envsetup.sh
breakfast rosemary
device/xiaomi/rosemary_mainline/scripts/apply_platform_patches.sh
m pixelos -j$(nproc)
```

`apply_platform_patches.sh` applies the Connectivity BPF SELinux compatibility
patch (`patches/0001-connectivity-jniClatCoordinator-BPF-selinux-mismatch.patch`).

## Updating the prebuilt kernel on GitHub

The kernel can be rebuilt and committed here without downloading an artifact:

1. Open **Actions → Update prebuilt Android kernel → Run workflow**.
2. The workflow clones `sorumstylXjava/Linux-mainlane-rosemary` (default
   `main`), builds the kernel with the Android config + Rust drivers, stages
   `Image.gz`, DTB, flat `.ko` modules, `config`, `kernelrelease.txt`,
   `SHA256SUMS`, and `modules.load.normal`, then commits them to this repo.

The first push of the workflow file also triggers a build. If the push from a
workflow fails, enable **Settings → Actions → General → Workflow permissions →
Read and write permissions** for the repository.

## Boot logger

`init.rosemary.rc` starts a oneshot `logcat` service on `boot`:

```
logcat -b all -v threadtime -f /metadata/boot_log.txt -r 4096 -n 4
```

After a failed boot or bootloop, inspect `/metadata/boot_log.txt`.

## Bringup notes

- `ro.boot.hardware` on this MT6785 bootloader is `mt6785` (same as LineageOS
  rosemary), hence canonical `init.mt6785.rc`/`fstab.mt6785` plus `rosemary`
  aliases.
- Kernel cmdline currently includes `androidboot.selinux=permissive audit=0`;
  remove both after SELinux enforcing is verified.
- DTBO is not built or used: DTB is embedded in the boot image
  (`BOARD_INCLUDE_DTB_IN_BOOTIMG=true`). Run `fastboot erase dtbo` before first
  boot to drop the stock overlay.
- PixelOS `vendor/custom` (`PixelOS-AOSP/android_vendor_custom`, branch
  `seventeen-qpr2`) is synced by the PixelOS manifest; the product is
  `custom_rosemary` (`custom_rosemary.mk`).
- Device/vendor GitHub repos are published under `sorumstylXjava` and referenced
  by `local_manifests/rosemary_mainline.xml` (branch `main`).

## Known bringup TODOs

- Verify on-device: ALSA card id/UID, UCM controls/jack name, PCM playback and
  capture, Wi-Fi AIDL HAL, Bluetooth MAC/HCI, DRM card ordering for
  `vendor.minigbm.device` (currently unset), firmware paths, and module load
  order.
- Factory MAC/BT address: `nvdata_mac` falls back to a stable serial-derived
  address. To use the factory address, copy the read-only stock nvdata record
  to `vendor/firmware/rosemary/nvdata/APCFG/APRDEB/{WIFI,BT_Addr}` in the
  vendor repo (not present in stock firmware images).
- Fingerprint: kernel driver `goodix_fp` is built, but no userspace fingerprint
  HAL is included yet; `android.hardware.fingerprint.xml` is intentionally not
  advertised until the HAL is implemented.
- NFC: kernel `st-nci` modules are built, but firmware/config/HAL are not
  included yet.
- Telephony: `TARGET_RADIO_HAL` is unset; calls/SMS/data modem userspace is not
  configured.
- Remove `androidboot.selinux=permissive audit=0` after SELinux enforcing is
  verified.
- Check `virtual_ab_ota`/VAB requirements (`dm-user`, snapuserd) if OTA parity
  with stock is needed.
