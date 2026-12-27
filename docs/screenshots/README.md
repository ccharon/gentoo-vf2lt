# Screenshots

Taken in QEMU at 1920x1080 from the real image: kernel 7.3.11, `vf2lt-config-5`, U-Boot 2026.10 with the patches of
this repository. Differences to the board:

- The hardware in the messages is the QEMU `virt` machine, not the JH7110. The device tree is the one of QEMU.
- QEMU has no JH7110 display. U-Boot was built for QEMU with its Bochs display driver and counts down 5 s; Linux uses the
  `bochs` driver and renders in software. On the board the HDMI driver is built in and shows kernel messages earlier.
- The user is named `gentoo` here; the user name of a real image comes from `target/ids`.

## U-Boot

![U-Boot with logo and countdown](1-u-boot.png)

## systemd-boot

![systemd-boot menu](2-systemd-boot.png)

## Kernel log

The first lines of `dmesg`, shown on a text console after the start (some memory lines left out).

![Kernel log](3-kernel-log.png)

## Boot messages

![Boot messages of kernel and systemd](4-boot-messages.png)

## Login screen (SDDM on KWin)

![SDDM login screen](5-login.png)

## LXQt on KWin

![LXQt desktop](6-lxqt-desktop.png)

![LXQt with start menu, file manager and terminal](7-lxqt-windows.png)
