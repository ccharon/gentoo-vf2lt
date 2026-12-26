# Gentoo auf dem VisionFive 2 Lite - Startskript fuer U-Boot
# Aufruf: Werks-U-Boot ueber vf2_uEnv.txt (Partition 3), Mainline-U-Boot direkt.
#
# Normalfall:  U-Boot -> systemd-boot (EFI) -> UKI
# Rueckfall:   U-Boot -> Kernel + Device-Tree direkt (booti)
# In vf2lt.env (Textdatei auf dieser Partition) erzwingt vf2lt_mode=direct den Rueckfall.

test -n "${distro_bootpart}" || setenv distro_bootpart 3
setenv vf2lt_dev "${devtype} ${devnum}:${distro_bootpart}"
setenv vf2lt_mode efi
echo "vf2lt: Start von ${vf2lt_dev}"

if load ${vf2lt_dev} ${scriptaddr} /vf2lt.env; then
  env import -t ${scriptaddr} ${filesize}
fi

if load ${vf2lt_dev} ${fdt_addr_r} /vf2lt/board.dtb; then
  fdt addr ${fdt_addr_r}
  fdt resize 8192
  # Werks-U-Boot: echte RAM-Groesse eintragen (2/4/8 GB), Mainline macht das selbst
  if test -n "${memory_addr}"; then
    if test -n "${memory_size}"; then fdt memory 0x${memory_addr} 0x${memory_size}; fi
  fi
fi

if test "${vf2lt_mode}" = "efi"; then
  if load ${vf2lt_dev} ${kernel_addr_r} /EFI/BOOT/BOOTRISCV64.EFI; then
    echo "vf2lt: systemd-boot"
    bootefi ${kernel_addr_r} ${fdt_addr_r}
  fi
  echo "vf2lt: EFI-Start fehlgeschlagen, starte Kernel direkt"
fi

setenv bootargs "${vf2lt_args}"
load ${vf2lt_dev} ${kernel_addr_r} /vf2lt/Image && booti ${kernel_addr_r} - ${fdt_addr_r}
echo "vf2lt: kein startbarer Kernel gefunden"
