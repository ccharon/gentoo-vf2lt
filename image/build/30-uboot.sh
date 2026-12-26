#!/bin/bash
# OpenSBI + U-Boot for the board, plus a mainline QEMU build for the boot test
set -e
export CROSS_COMPILE=riscv64-linux-gnu-
rm -rf /tmp/b; mkdir /tmp/b; cd /tmp/b; cp -r /ref/opensbi /ref/u-boot .
make -s -C opensbi PLATFORM=generic FW_TEXT_START=0x40000000 -j6 >/dev/null 2>&1; echo opensbi ok
(cd u-boot; make -s starfive_visionfive2_defconfig; make -s -j6 OPENSBI=/tmp/b/opensbi/build/platform/generic/firmware/fw_dynamic.bin > /out/board.log 2>&1 || tail -20 /out/board.log
 cp spl/u-boot-spl.bin.normal.out u-boot.itb /out/ && echo board ok
 make -s mrproper; make -s qemu-riscv64_smode_defconfig; make -s -j6 >/out/qemu-new.log 2>&1 || tail /out/qemu-new.log; cp u-boot.bin /out/qemu-mainline.bin && echo qemu-mainline ok)
ls -l /out
