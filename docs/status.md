# Status

Last change: 2026-12-27. First boot on the board: factory U-Boot, systemd-boot, kernel, SD card and NVMe
detection work. User space crashed because of the EFI framebuffer (see changelog); the fixed image is not
tested on the board yet.

| Component | Version | Built | QEMU | Board |
|---|---|---|---|---|
| Kernel | gentoo-kernel 7.3.11 + 58 patches | yes, as Gentoo package | full image runs | boots, sees 8 GB RAM, SD card and NVMe |
| Boot chain via systemd-boot + UKI | U-Boot 2021.10 (vendor source) and 2026.10 | yes | works with both | works with the factory U-Boot |
| Boot chain, direct fallback | same | yes | works with both | open |
| Mesa | 26.3.2 + 7 patches | yes | software rendering only | GPU driver open |
| SDDM, LXQt on KWin, KDE parts | 2.5 / 6.7.6 / Qt 6.12.1 | yes | login, desktop, shortcuts, System Settings, lock/unlock | open |
| `vf2lt-install-ssd` | - | yes | copy to a second disk boots on its own | open |
| U-Boot for SPI (optional) | 2026.10 + OpenSBI 1.9 | yes | finds and boots the system unattended (both modes) | `vf2lt-flash-spi` open (tested on simulated flash) |
| HDMI, GPU, Wi-Fi, HDMI audio | - | yes | cannot be emulated | open |

The full image was tested with `image/build/70-vm.py`: it starts the kernel of the image directly,
because the UKI carries the device tree of the board.

The QEMU boot test (`image/build/40-boottest.sh`) uses the QEMU `virt` machine and its device tree,
and systemd-boot/ukify from Debian 13. It proves the scripts, the EFI path and the kernel, not the
JH7110 drivers. The vendor U-Boot was built from the vendor source for QEMU with the upstream
`common/main.c`; the binary in the SPI flash of the board may behave differently.

## Known limits

- HDMI output: 4K at 30 Hz or 1440p at 60 Hz at most (board specification, patch 0058).
- The start menu does not open by key before the first mouse click of a session (Wayland popup rules).
- No Bluetooth: the submitted AIC8800 driver only covers Wi-Fi.
- PowerVR Vulkan is marked experimental for this GPU in Mesa.

- An expired password cannot be changed in SDDM (it only reports a failed login). Therefore
  `vf2lt-first-login` asks for new passwords at the first graphical login; sshd is off until then.

## Changelog

- 2026-12-27: `video=efifb:off` in the command line, `CONFIG_FB_EFI` off for the next kernel build (the 7.3.11
  kernel in the image still contains it). The console wrote pixels into the swiotlb buffer of the SD card:
  corrupted reads, crashing programs and a broken ext4 journal on the first board test.
- 2026-12-26: First complete image. Global shortcuts for KWin, first-login helper, user name from `target/ids`,
  default resolution 1920x1080 at 60 Hz, HDMI modes above 297 MHz rejected (patch 0058).
- 2026-12-26: Settings tuned for 8 GB RAM; boot test verifies that all 8 GB arrive on both boot paths.
- 2026-12-26: Initial version. Patch set ported to 7.3.11, test build and QEMU boot tests passed.
