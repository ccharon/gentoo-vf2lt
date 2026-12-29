# U-Boot: backup, test and rescue

The board starts from the SPI flash. If U-Boot in it is broken, the board still accepts one over the serial line: hold
the **BOOT** button while switching it on (UART boot mode of the boot ROM). Nothing on the board has to work for that.

Needed: a PC with a 3.3 V USB serial adapter (pin 6 or 9 GND, 8 TX, 10 RX, 115200 8N1), `lrzsz`, and a directory with
`u-boot-spl.bin.normal.out` and `u-boot.itb`. Keep these files and the backup of the flash **on the PC**, not only on
the board.

## Backup

`vf2lt-flash-spi` makes one in `/root/spi-backup-*` before it writes. By hand, as root:

    for n in 0 1 2; do cat /dev/mtd$n > mtd$n.bin; cmp /dev/mtd$n mtd$n.bin; done; cat /proc/mtd

`mtd0` = `spl`, `mtd1` = `uboot-env`, `mtd2` = `uboot`. Never add these files to the repository.

## Try a new U-Boot without writing it

    tools/uart-boot DIR /dev/ttyUSB0

Start the command, then hold BOOT, switch the board on and **keep the button pressed for about 30 s**, until the script
says that it can be released. The SPL reads the button again: if it is not pressed, U-Boot comes from the SPI flash.
Sending U-Boot then takes almost 3 minutes. SPL and U-Boot run from RAM and boot the installed system. The flash is not
changed; without the button the board starts as before.

The VisionFive 2 (not Lite) has no such button but two switches, RGPIO_0 and RGPIO_1: set both to H before switching the
board on, and both back to L when you are done.

## Rescue

1. Start the board as above with a U-Boot known to work. Linux boots from the SSD or the SD card.
2. As root write the backup back. Check the names in `/proc/mtd` first:

       flashcp -v mtd2.bin /dev/mtd2
       flashcp -v mtd1.bin /dev/mtd1
       flashcp -v mtd0.bin /dev/mtd0

3. Switch off, then on without the button.

If no Linux starts either, stop at the U-Boot prompt: `sf probe`, then `sf update` with files loaded from the FAT
partition of an SD card writes the flash as well (`spl` at 0x0, `uboot-env` at 0xf0000, `uboot` at 0x100000).

## See all kernel messages while booting

The command line has `loglevel=4`, so only errors reach HDMI and the serial console. For one start: press `e` in the boot
menu and delete it. For good: remove it from `/etc/kernel/cmdline`, then as root

    kernel-install add $(uname -r) /lib/modules/$(uname -r)/vmlinuz
