# TWRP 4.9 Bringup & Build Log — Acer One 8 T4-82L (`T482L`)

## 1. Repositories & Reference Images
- **TWRP Device Tree**: `https://github.com/ikaris375/acer-one-8-t482l-twrp`
- **4.9 Kernel Tree**: `https://github.com/ikaris375/acer-one-8-t482l-kernel-4.9` (`main` @ `ff358b0f05d768145cbd46638b070b926361a967`)
- **Local Reference Images** (kept untracked via `.gitignore`):
  - `recovery.img` (33,554,432 bytes): Working TWRP 11 (`SDK 30`, `RQ1A.210205.004`, `16.1.0`)
  - `boot.img` (33,554,432 bytes): Stock Android 10 boot image (`os=10.0.0`, `patch=2021-11`)

---

## 2. Image Inspection Findings

### 2.1 Boot Header v2 & Kernel
- **Kernel**: `Linux version 4.9.190+` (`#2 SMP PREEMPT Thu Dec 9 19:53:25 CST 2021`), gzip-compressed `Image.gz` (`9,378,369` bytes in `recovery.img`, `9,450,531` bytes in `boot.img`).
- **Header**: `header_ver=2`, `pagesize=2048` (`0x800`), `kerneladdr=0x40080000`, `ramdiskaddr=0x51b00000`, `tagsaddr=0x47880000`, `base=0x40000000`.
- **DTB / DTBO**:
  - `dtb.img`: `92,237` bytes (DTBO table header `0x1eabb7d7`, `dtb_addr=0x41f78000` in `recovery.img`, `0x47880000` in `boot.img`).
  - `recovery_dtbo`: `42,108` bytes (`rec_dtbo_off=25845760` in `recovery.img`).
- **Cmdline**: `bootopt=64S3,32N2,64N2 buildvariant=user`

### 2.2 Partitions & Storage
- **Layout**: Non-A/B with Dynamic Partitions (`system`, `vendor`, `product` logical).
- **Fstab (`recovery.fstab`)**:
  - `system`, `vendor`, `product`: `ext4`, `logical,first_stage_mount`
  - `/data`: `/dev/block/platform/bootdevice/by-name/userdata` (`ext4`, `fileencryption=aes-256-xts`)
  - `/metadata`: `/dev/block/platform/bootdevice/by-name/md_udc` (`ext4`)
  - `/misc`: `/dev/block/platform/bootdevice/by-name/para` (`emmc`)
- **TWRP Flags (`twrp.flags`)**:
  - `vbmeta`, `vbmeta_system`, `vbmeta_vendor`, `boot`, `recovery`, `dtbo`, `cache`, `metadata`, `persist`, `persistent`
  - MTK partitions: `protect_f`, `protect_s`, `nvdata`, `nvcfg`, `nvram`, `proinfo`, `bootloader` (`lk`), `bootloader2` (`lk2`), `logo`, `expdb`, `seccfg`, `tee1`, `tee2`
  - Removable storage: `/external_sd` (`/dev/block/mmcblk1p1` / `/dev/block/mmcblk1`) and `/usb-otg` (`/dev/block/sdd1` / `/dev/block/sdd`)

### 2.3 Decryption (FBE + Microtrust TEE)
- **Props**: `ro.crypto.volume.filenames_mode=aes-256-cts`, `TW_USE_FSCRYPT_POLICY := 1`
- **Services & Blobs** (`recovery/root/vendor/`):
  - `vendor/bin/teei_daemon` (depends on `libimsg_log.so`)
  - `vendor/bin/hw/android.hardware.keymaster@3.0-service` (depends on `libhidltransport.so`, `libkeymaster3device.so`)
  - `vendor/bin/hw/android.hardware.gatekeeper@1.0-service` (uses `gatekeeper.mt6761.so`, `libTEECommon.so`, `libimsg_log.so`)
  - `vendor/thh/ta/*.ta` (3 trusted applications)
  - `init.recovery.mt8766.rc` & `init.recovery.microtrust.rc`

### 2.4 MTP & USB (`init.recovery.usb.rc`)
- Uses `configfs` (`usb_gadget/g1`) with `musb-hdrc`, `ffs.adb`, `mtp.gs0`, and `mass_storage.0`.
- `ueventd.rc` grants `/dev/mtp_usb` (`0660 root mtp`).
- `BoardConfig.mk` sets `TW_HAS_MTP := true`, `TW_MTP_DEVICE := /dev/mtp_usb`, `TW_EXCLUDE_DEFAULT_USB_INIT := true`.

---

## 3. Chronological Change Log

### 2026-12-30 — Initial Tree Creation & GitHub Sync
- Unpacked `recovery.img` and `boot.img` to extract exact header offsets, kernel `Image.gz`, `dtb.img`, `recovery_dtbo`, init scripts, `recovery.fstab`, `twrp.flags`, `ueventd.rc`, and vendor decryption/firmware blobs.
- Created device tree makefiles at repository root:
  - `Android.mk`, `AndroidProducts.mk`, `BoardConfig.mk`, `device.mk`, `twrp_T482L.mk`, `system.prop`, `vendorsetup.sh`, `README.md`, `.gitignore`.
- Initialized Git and configured remote `https://github.com/ikaris375/acer-one-8-t482l-twrp.git`.
- Removed obsolete `vendorsetup.sh` (`COMMON_LUNCH_CHOICES` in `AndroidProducts.mk` handles lunch targets).
- Fixed duplicate `android.hardware.health@2.1.xml` target conflict by removing `recovery/root/vendor/etc/vintf/manifest/android.hardware.health@2.1.xml` (already provided by `android.hardware.health@2.1-service`).
- Fixed `dtb.img` ninja rule by renaming `prebuilt/dtb.img` -> `prebuilt/dtb.dtb` and using `BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt` in `BoardConfig.mk` (matching AOSP 11 `build/make/core/Makefile`).
- Built `twrp_T482L-eng` locally with `mka recoveryimage -j10` in `07:46` (`#### build completed successfully ####`).
- **Output Image**: `twrp-T482L-4.9-built.img` (copied from `twrp_aosp/out/target/product/T482L/recovery.img`)
  - Size: 28 MB (`rsize=19286833`, `ksize=9378369`, `rec_dtbo_size=42108`, `dtb_size=92237`, `header_ver=2`, `dtb_addr=0x41f78000`)
  - SHA-256: `9cf9c22a7c873bdc66399f126a2baa5aad2b614442a8cc0747ef71a8a9376cf1`
  - Verified `recovery/root/`: `init.recovery.{mt8766,microtrust,usb}.rc`, `recovery.fstab`, `twrp.flags`, `fastbootd`, `libhidltransport.so`, `teei_daemon`, `keymaster@3.0`, `gatekeeper@1.0`, `prop.default` (`ro.hardware=mt8766`, `ro.crypto.volume.filenames_mode=aes-256-cts`, `ro.sys.usb.storage.type=mtp`).
- **Status**: Ready to flash (`fastboot flash recovery twrp-T482L-4.9-built.img`). On-device hardware testing (touch, MTP, SD/USB-OTG, FBE decryption) pending user flash.
