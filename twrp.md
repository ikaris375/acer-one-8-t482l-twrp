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
- **Boot Test #1 Result**: `fastboot flash recovery` + `fastboot boot` failed to boot into TWRP.
  - **Root Cause**: `BOARD_MKBOOTIMG_ARGS` omitted `--kernel_offset $(BOARD_KERNEL_OFFSET)`, causing `mkbootimg` to default to `0x00008000` (`kaddr=0x40008000`) instead of `0x00080000` (`kaddr=0x40080000` as in working `recovery.img` and stock `boot.img`).
  - **Fix**: Added `--kernel_offset $(BOARD_KERNEL_OFFSET)` to `BOARD_MKBOOTIMG_ARGS` in `BoardConfig.mk`, and added `libkeymaster3device` + `libpuresoftkeymasterdevice` to `PRODUCT_PACKAGES` in `device.mk` (matching working `recovery.img`).
- **Boot Test #2 Result**:
  - `recovery` booted into **TWRP 3.7.0_11-0** (`Linux 4.9.190+`).
  - **MTP**: Working (`sys.usb.config=mtp,adb`, `sys.usb.state=mtp,adb`, `/dev/mtp_usb`, mounted on host as `mtp://acer_Acer_One_8_T4-82L_0123456789ABCDEF/`).
  - **Decryption**: Failed (`ro.crypto.state=encrypted`, `/sdcard` filenames still encrypted).
    - **Root Cause**: `android.hardware.keymaster@3.0-service` exited in a loop with `Could not get passthrough implementation for android.hardware.keymaster@3.0::IKeymasterDevice/default.` because `vendor/lib64/hw/android.hardware.keymaster@3.0-impl.so` was missing from `recovery/root/vendor/lib64/hw/`.
  - **Fixes**:
    - Pulled `android.hardware.keymaster@3.0-impl.so` from stock `/vendor/lib64/hw/` into `recovery/root/vendor/lib64/hw/`.
    - Set `TW_DEVICE_VERSION := ikaris` in `BoardConfig.mk` so TWRP displays `3.7.0_11-ikaris`.
    - **Root Cause (Part 2)**: In Test #3 (`3.7.0_11-ikaris`), `android.hardware.keymaster@3.0-service` failed `dlopen(android.hardware.keymaster@3.0-impl.so)` due to missing symbol `_ZNK9keymaster21EcdsaOperationFactory15CreateOperationEONS_3KeyERKNS_16AuthorizationSetEP17keymaster_error_t` in Android 11's `libkeymaster_portable.so`.
    - **Fix (Part 2)**: Pulled the matching Android 10 VNDK-29 libraries (`libkeymaster_messages.so`, `libkeymaster_portable.so`, `libpuresoftkeymasterdevice.so`, `libsoftkeymasterdevice.so`) from stock `/system/lib64/vndk-29/` into `recovery/root/vendor/lib64/`.
    - **Root Cause (Part 3)**: Recovery's default linker namespace searched `/system/lib64` before `/vendor/lib64`, still loading Android 11's `libkeymaster_portable.so`. Verified live that `LD_LIBRARY_PATH=/vendor/lib64:/system/lib64` makes `android.hardware.keymaster@3.0-service` stay running cleanly on `binder_ioctl_write_read`.
    - **Fix (Part 3)**: Added `setenv LD_LIBRARY_PATH /vendor/lib64:/system/lib64` to `service keymaster-3-0` and `service gatekeeper-1-0` in `recovery/root/init.recovery.mt8766.rc`.
    - **Root Cause (Part 4)**: In Test #5, `keymaster-3-0`, `gatekeeper-1-0`, and `teei_daemon` all ran cleanly (`TEEI_BOOT_OK`), and `ro.twrp.version=3.7.0_11-ikaris` + `/dev/block/mapper/{system,vendor,product}` + MTP worked, but `fscrypt_initialize_systemwide_keys` failed with `Invalid file contents encryption mode: aes-256-xts\r` because `recovery.fstab` and `twrp.flags` had CRLF (`\r\n`) line endings from the unpacked reference image.
    - **Fix (Part 4)**: Converted `recovery/root/system/etc/recovery.fstab` and `recovery/root/system/etc/twrp.flags` to Unix LF (`\n`) line endings.
    - **Root Cause (Part 5)**: In Test #6, `android.hardware.keymaster@3.0::IKeymasterDevice/default` and `gatekeeper@1.0::IGatekeeper/default` both registered cleanly with `hwservicemanager`, and `fscrypt` found `/data/unencrypted/key`, but `IServiceManager::getService()` returned `nullptr` (`Check failed: serviceManager Could not retrieve ServiceManager`) because `/system/etc/vintf/manifest.xml` was missing from the recovery ramdisk.
    - **Fix (Part 5)**: Copied `/system/etc/vintf/` (framework `manifest.xml`, compatibility matrices, and sub-manifests) from the working reference `recovery.img` into `recovery/root/system/etc/vintf/`.
    - **Root Cause (Part 6)**: In Test #7, `recovery` booted cleanly without crashing, and `keymaster@3.0` + `gatekeeper@1.0` + `teei_daemon` all stayed running, but `android.hardware.keymaster@3.0-impl` logged `Could not find any keystore module, using software-only implementation.` because `vendor/lib64/hw/keystore.mt6761.so` (and `kmsetkey.{mt6761,default}.so`) were missing, so software keymaster couldn't unwrap the TEE-bound `/data/unencrypted/key`.
    - **Fix (Part 6)**: Pulled `keystore.mt6761.so`, `kmsetkey.mt6761.so`, and `kmsetkey.default.so` from stock `/vendor/lib64/hw/` into `recovery/root/vendor/lib64/hw/`.
- **Test #8 Result (PASSED)**:
  - **Image**: `twrp-T482L-4.9-built.img` (`28,346 KB`, SHA-256 `59746bd57982d193bee9534f19748e2d542e947d36024d1b326e9ae0431ff7f9`)
  - **Version**: `3.7.0_11-ikaris` (`Linux 4.9.190+`)
  - **FBE Decryption**: **WORKING** (`twrp.decrypt.done=true`, `User 0 Decrypted Successfully!`, `SoftwareWrappedKeymaster2Device` `SECURITY_LEVEL: TRUSTED_ENVIRONMENT`, `/sdcard` folders `Android`, `DCIM`, `Download`, `TWRP`, etc. visible).
  - **MTP & ADB**: **WORKING** (`sys.usb.state=mtp,adb`, mounted on host as `mtp://acer_Acer_One_8_T4-82L_0123456789ABCDEF/`).
  - **Dynamic Partitions (NikGApps / Zip Flashing)**: **WORKING** (`twrp mount system`, `vendor`, `product` all mount/unmount cleanly via `/dev/block/mapper/`).
  - **Note on Wipe Menu**: `system`, `vendor`, and `product` are logical partitions inside `super` and are intentionally hidden from TWRP's Wipe menu; ROM/GApps zips mount and flash them automatically.
  - **Note on `/external_sd`**: Configured in `twrp.flags` (`/dev/block/mmcblk1p1` / `/dev/block/mmcblk1`) with `TW_INCLUDE_NTFS_3G := true`; no physical SD card was inserted during this test.
- **Test #9 Result — Lockscreen Pattern/PIN FBE Decryption (PASSED)**:
  - After formatting `/data`, setting a lockscreen pattern/password in Android 10, and rebooting into TWRP `3.7.0_11-ikaris`:
    - `decrypt_pattern` -> `trydecrypt` -> `User 0 Decrypted Successfully!` -> `Data successfully decrypted` (`twrp.decrypt.done=true`).
    - `/sdcard` decrypted (`Alarms`, `Android`, `DCIM`, `Download`, `TWRP`, etc.).
    - `MTP` active (`sys.usb.state=mtp,adb`, mounted on host as `mtp://acer_Acer_One_8_T4-82L_0123456789ABCDEF/`).
### 2026-12-30 — Touch-to-Wake Fix (`TW_NO_SCREEN_BLANK`)
- **Issue**: When TWRP blanked the framebuffer (`FBIOBLANK`), MediaTek's `mtk-tpd` driver suspended touch (`tpd_fb_notifier_callback`), requiring the Power button to wake instead of single-tap touch.
- **Fix**: Added `TW_NO_SCREEN_BLANK := true` to `BoardConfig.mk` (with verified `/sys/class/leds/lcd-backlight/brightness`, `max=255`) so TWRP dims backlight to 0 instead of blanking `fb`, keeping touch active for tap-to-wake.
- **Result (PASSED)**: Single-tap wake from screen sleep verified working on-device (`1db8af79bc0c86aaa9b8c405a6f4018975aef22c4c6e67f2d9d035f979232807`).
- **Release**: Published on GitHub Releases as `v3.7.0_11-ikaris-v2` (`twrp_4.9_ikaris.img`, `27.7 MB`, SHA-256 `1db8af79bc0c86aaa9b8c405a6f4018975aef22c4c6e67f2d9d035f979232807`).
