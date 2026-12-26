#!/bin/bash
# OpenSBI + U-Boot fuer das Board, dazu zwei QEMU-Varianten fuer den Boottest
set -e
export CROSS_COMPILE=riscv64-linux-gnu-
rm -rf /tmp/b; mkdir /tmp/b; cd /tmp/b; cp -r /ref/opensbi /ref/u-boot /ref/sf-uboot .
make -s -C opensbi PLATFORM=generic FW_TEXT_START=0x40000000 -j6 >/dev/null 2>&1; echo opensbi ok
(cd u-boot; make -s starfive_visionfive2_defconfig; make -s -j6 OPENSBI=/tmp/b/opensbi/build/platform/generic/firmware/fw_dynamic.bin > /out/board.log 2>&1 || tail -20 /out/board.log
 cp spl/u-boot-spl.bin.normal.out u-boot.itb /out/ && echo board ok
 make -s mrproper; make -s qemu-riscv64_smode_defconfig; make -s -j6 >/out/qemu-new.log 2>&1 || tail /out/qemu-new.log; cp u-boot.bin /out/qemu-mainline.bin && echo qemu-mainline ok)
(cd sf-uboot; make -s qemu-riscv64_smode_defconfig
for o in CMD_SYSBOOT CMD_BOOTEFI CMD_NVME NVME NVME_PCI CMD_FAT CMD_GPT CMD_PART CMD_FS_GENERIC CMD_EFIDEBUG CMD_PCI; do echo CONFIG_$o=y >> .config; done
 make -s olddefconfig; make -s -j6 HOSTCFLAGS="-Wno-error -std=gnu11 -fcommon" KCFLAGS="-Wno-error -Wno-implicit-function-declaration -Wno-int-conversion -Wno-incompatible-pointer-types" >/out/qemu-vendor.log 2>&1 || tail -25 /out/qemu-vendor.log; cp u-boot.bin /out/qemu-vendor.bin && echo qemu-vendor ok)
ls -l /out
