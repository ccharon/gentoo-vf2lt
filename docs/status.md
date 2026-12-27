# Status

Last change: 2026-12-27. The system runs on the board from the NVMe SSD (before that from the SD card), booted by the factory U-Boot: desktop
on HDMI, GPU, Wi-Fi, keyboard and mouse work.

| Component | Version | Built | QEMU | Board |
|---|---|---|---|---|
| Kernel | gentoo-kernel 7.3.11 + 58 patches | yes, as Gentoo package | full image runs | runs, sees 8 GB RAM, SD card and NVMe |
| Boot chain via systemd-boot + UKI | U-Boot 2021.10 (vendor source) and 2026.10 | yes | works with both | works with the factory U-Boot |
| Boot chain, direct fallback | same | yes | works with both | open |
| Mesa | 26.3.2 + 127 patches | yes | software rendering only | GPU driver works, `gpubench` and `tools/desktop-test` pass |
| SDDM, LXQt on KWin, KDE parts | 2.5 / 6.7.6 / Qt 6.12.1 | yes | login, desktop, shortcuts, System Settings, lock/unlock | login and desktop work, the rest open |
| `vf2lt-install-ssd` | - | yes | copy to a second disk boots on its own | works, the board boots from the SSD without SD card |
| U-Boot for SPI (optional) | 2026.10 + OpenSBI 1.9 | yes | finds and boots the system unattended (both modes) | `vf2lt-flash-spi` open (tested on simulated flash) |
| HDMI | - | yes | cannot be emulated | 1920x1080 at 60 Hz works |
| Wi-Fi | - | yes | cannot be emulated | WPA2 on 5 GHz works, WPA3 does not |
| HDMI audio | - | yes | cannot be emulated | open |

The full image was tested with `image/build/70-vm.py`: it starts the kernel of the image directly,
because the UKI carries the device tree of the board.

The QEMU boot test (`image/build/40-boottest.sh`) uses the QEMU `virt` machine and its device tree,
and systemd-boot/ukify from Debian 13. It proves the scripts, the EFI path and the kernel, not the
JH7110 drivers. The vendor U-Boot was built from the vendor source for QEMU with the upstream
`common/main.c`; the binary in the SPI flash of the board may behave differently.

## GPU speed

`tools/gpubench.c`: full-HD image copied by the GPU, the pattern of a compositor. Measured on the board with the
`schedutil` governor.

| Mesa | copies per second |
|---|---|
| 26.3.2 + 7 patches (first image) | 12.9 |
| 26.3.2 + 127 patches, first build (patch 0127 incomplete) | 101 to 104 |
| 26.3.2 + 127 patches | 121 to 124 |

Copying memory with the CPU reaches about 496 MB/s.

## Known limits

- HDMI output: 4K at 30 Hz or 1440p at 60 Hz at most (board specification, patch 0058).
- The start menu does not open by key before the first mouse click of a session (Wayland popup rules).
- No Bluetooth: the submitted AIC8800 driver only covers Wi-Fi.
- No boot text on the monitor: the factory U-Boot shows its logo but prints to the serial port only. Mainline U-Boot
  2026.10 has no display driver for the JH7110, so not even the logo appears with it.
- PowerVR Vulkan is marked experimental for this GPU in Mesa.

- An expired password cannot be changed in SDDM (it only reports a failed login). Therefore
  `vf2lt-first-login` asks for new passwords at the first graphical login; sshd is off until then.

## Changelog

- 2026-12-27: Moved to the SSD with `vf2lt-install-ssd`. Boot takes about 10 s from kernel start to the login screen
  (`systemd-analyze`). Sequential read about 175 MB/s. `fstrim.timer` enabled by hand on the board.
- 2026-12-27: `vf2lt-config-3`: thin black dashes on the screen fixed by denying access to `/dev/udmabuf`
  (explanation in `docs/patches.md`, section KWin). Confirmed by eye and by reading back KWin's buffers.
- 2026-12-27: Mesa: 127 patches instead of 7 (`docs/patches.md`), about nine times faster. The first build of it
  crashed KWin when windows opened, because of push descriptors that are new in Mesa 26.3; fixed in patch 0127.
- 2026-12-27: `vf2lt-config-2`: CPU governor `schedutil` (the kernel default left the CPU at 625 MHz), KWin
  settings for the weak GPU, WPA2 preferred on mixed networks.
- 2026-12-27: `video=efifb:off` in the command line, `CONFIG_FB_EFI` off for the next kernel build (the 7.3.11
  kernel in the image still contains it). The console wrote pixels into the swiotlb buffer of the SD card:
  corrupted reads, crashing programs and a broken ext4 journal on the first board test.
- 2026-12-26: First complete image. Global shortcuts for KWin, first-login helper, user name from `target/ids`,
  default resolution 1920x1080 at 60 Hz, HDMI modes above 297 MHz rejected (patch 0058).
- 2026-12-26: Settings tuned for 8 GB RAM; boot test verifies that all 8 GB arrive on both boot paths.
- 2026-12-26: Initial version. Patch set ported to 7.3.11, test build and QEMU boot tests passed.
