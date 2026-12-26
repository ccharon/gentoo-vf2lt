# Status

Last change: 2026-12-26. Image build in progress.

| Component | Version | Built | QEMU | Board |
|---|---|---|---|---|
| Kernel | gentoo-kernel 7.3.11 + 57 patches | yes, test build outside Portage (GCC 14, cross) | boots, root on NVMe | open |
| Boot chain via systemd-boot + UKI | U-Boot 2021.10 (vendor source) and 2026.10 | yes | works with both | open |
| Boot chain, direct fallback | same | yes | works with both | open |
| Mesa | 26.3.2 + 7 patches | open (patches apply) | n/a | open |
| KDE parts / Qt | 6.7.6 / 6.12.1 | open | open | open |
| LXQt on KWin | 2.5 / 6.7.6 | open | open | open |
| U-Boot for SPI (optional) | 2026.10 + OpenSBI 1.9 | yes | QEMU build of U-Boot finds and boots the system unattended (both modes); flash script not run yet | open |

The QEMU boot test (`image/build/40-boottest.sh`) uses the QEMU `virt` machine and its device tree,
and systemd-boot/ukify from Debian 13. It proves the scripts, the EFI path and the kernel, not the
JH7110 drivers. The vendor U-Boot was built from the vendor source for QEMU with the upstream
`common/main.c`; the binary in the SPI flash of the board may behave differently.

## Known limits

- No Bluetooth: the submitted AIC8800 driver only covers Wi-Fi.
- PowerVR Vulkan is marked experimental for this GPU in Mesa.

## Changelog

- 2026-12-26: Settings tuned for 8 GB RAM; boot test verifies that all 8 GB arrive on both boot paths.
- 2026-12-26: Initial version. Patch set ported to 7.3.11, test build and QEMU boot tests passed.
