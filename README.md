# TWRP Device Tree for Acer One 8 T4-82L (`T482L`)

- **SoC**: MediaTek MT8766 / MT6761 (`tb8766p1_64_bsp`)
- **Kernel**: Linux 4.9.190+ ([acer-one-8-t482l-kernel-4.9](https://github.com/ikaris375/acer-one-8-t482l-kernel-4.9))
- **Display**: 1080x1920 (`portrait_hdpi`)
- **Boot Header**: v2 (`pagesize=2048`, `dtb.img` + `recovery_dtbo`)

## Features
- **MTP & ADB**: ConfigFS USB gadget (`musb-hdrc`, `mtp.gs0`, `ffs.adb`)
- **FBE Decryption**: Microtrust TEE (`teei_daemon` + TAs), `keymaster@3.0`, `gatekeeper@1.0` (`gatekeeper.mt6761.so`)
- **Storage**: Dynamic partitions (`system`, `vendor`, `product`), `/data` (`ext4` + `aes-256-xts`/`aes-256-cts`), `/external_sd` (`mmcblk1p1`), `/usb-otg` (`sdd1`), NTFS-3G support
- **Fastbootd**: Included (`TW_INCLUDE_FASTBOOTD := true`)

## Build Instructions (TWRP 11 / `android-11.0` manifest)
```bash
git clone https://github.com/ikaris375/acer-one-8-t482l-twrp.git device/acer/T482L
. build/envsetup.sh
lunch twrp_T482L-eng
mka recoveryimage
```
