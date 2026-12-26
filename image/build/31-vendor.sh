export CROSS_COMPILE=riscv64-linux-gnu-; cp -r /ref/sf-uboot /tmp/v; cd /tmp/v
# main.c contains board-specific register accesses -> use the upstream version for QEMU
cp /build/main-upstream.c common/main.c
make -s qemu-riscv64_smode_defconfig
for o in CMD_SYSBOOT CMD_BOOTEFI CMD_NVME NVME NVME_PCI CMD_FAT CMD_GPT CMD_PART CMD_FS_GENERIC CMD_EFIDEBUG CMD_PCI CMD_EXT4; do echo CONFIG_$o=y >> .config; done
make -s olddefconfig
make -s -k -j8 HOSTCFLAGS="-w -std=gnu11 -fcommon" KCFLAGS="-w -fpermissive" >/out/qemu-vendor.log 2>&1; grep -E 'error|undefined|Error' /out/qemu-vendor.log | head -20
cp u-boot.bin /out/qemu-vendor.bin && echo vendor ok
