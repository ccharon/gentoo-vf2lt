# Gentoo on the VisionFive 2 Lite - U-Boot boot script
# Started by the factory U-Boot through vf2_uEnv.txt (partition 3), by mainline U-Boot directly.
#
# Normal path: U-Boot -> systemd-boot (EFI) -> UKI
# Fallback:    U-Boot -> kernel + device tree directly (booti)
# Setting vf2lt_mode=direct in vf2lt.env (text file on this partition) forces the fallback.

test -n "${distro_bootpart}" || setenv distro_bootpart 3
setenv vf2lt_dev "${devtype} ${devnum}:${distro_bootpart}"
setenv vf2lt_mode efi
echo "vf2lt: booting from ${vf2lt_dev}"

if load ${vf2lt_dev} ${scriptaddr} /vf2lt.env; then
  env import -t ${scriptaddr} ${filesize}
fi

if load ${vf2lt_dev} ${fdt_addr_r} /vf2lt/board.dtb; then
  fdt addr ${fdt_addr_r}
  fdt resize 8192
  # Factory U-Boot: fill in the real RAM size (2/4/8 GB); mainline does this itself
  if test -n "${memory_addr}"; then
    if test -n "${memory_size}"; then fdt memory 0x${memory_addr} 0x${memory_size}; fi
  fi
fi

if test "${vf2lt_mode}" = "efi"; then
  if load ${vf2lt_dev} ${kernel_addr_r} /EFI/BOOT/BOOTRISCV64.EFI; then
    echo "vf2lt: systemd-boot"
    bootefi ${kernel_addr_r} ${fdt_addr_r}
  fi
  echo "vf2lt: EFI boot failed, starting the kernel directly"
fi

setenv bootargs "${vf2lt_args}"
load ${vf2lt_dev} ${kernel_addr_r} /vf2lt/Image && booti ${kernel_addr_r} - ${fdt_addr_r}
echo "vf2lt: no bootable kernel found"
