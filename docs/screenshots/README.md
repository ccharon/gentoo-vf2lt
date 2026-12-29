# Screenshots

All pictures are 1920x1080. **U-Boot and the kernel log come from the board**, read from its frame buffer. The others were
taken in QEMU from the real image (kernel 7.3.11, `vf2lt-config-5`). Differences of the QEMU pictures to the board:

- The hardware in the messages is the QEMU `virt` machine, not the JH7110.
- Linux uses the `bochs` display driver and renders in software. On the board the HDMI driver is built in and shows kernel
  messages earlier.
- The user is named `gentoo`; the user name of a real image comes from `target/ids`.

## U-Boot (board)

Stopped at the prompt. The command in the last line only keeps the commands that saved the picture off the screen.

![U-Boot with logo and prompt](1-u-boot.png)

## systemd-boot (QEMU)

![systemd-boot menu](2-systemd-boot.png)

## Kernel log (board)

The first lines of `dmesg`, shown on a text console after the start. Some lines are left out (memory, SBI, anything with
serial numbers or MAC addresses), the partition ID is covered.

![Kernel log](3-kernel-log.png)

## Boot messages (QEMU)

![Boot messages of kernel and systemd](4-boot-messages.png)

## Login screen, SDDM on KWin (QEMU)

![SDDM login screen](5-login.png)

## KDE Plasma with Schiefer (board)

![Plasma desktop with the Schiefer dock](8-plasma-schiefer.png)

## LXQt on KWin (QEMU)

![LXQt desktop](6-lxqt-desktop.png)

![LXQt with start menu, file manager and terminal](7-lxqt-windows.png)
