# Status

Last change: 2026-12-29. The system runs on the board from the NVMe SSD, booted by mainline U-Boot 2026.10 from the SPI flash:
desktop on HDMI, GPU, Wi-Fi, keyboard and mouse work.

| Component | Version | Built | QEMU | Board |
|---|---|---|---|---|
| Kernel | gentoo-kernel 7.3.11 + 77 patches | yes, as Gentoo package | full image runs | runs, sees 8 GB RAM, SD card and NVMe |
| Boot chain via systemd-boot + UKI | U-Boot 2021.10 (vendor source) and 2026.10 | yes | works with both | works with both |
| Boot chain, direct fallback | same | yes | works with both | open |
| Mesa | 26.3.2 + 148 patches | yes | software rendering only | GPU driver works, `gpubench` and `tools/desktop-test` pass |
| SDDM, KDE Plasma, LXQt on KWin | 2.5 / 6.7.6 / Qt 6.12.1 | yes | LXQt only: login, desktop, shortcuts, System Settings, lock/unlock | login, desktop, lock/unlock in both sessions |
| `vf2lt-install-ssd` | - | yes | copy to a second disk boots on its own | works, the board boots from the SSD without SD card |
| U-Boot for SPI (optional) | 2026.10-r3 + OpenSBI 1.9 | yes | finds and boots the system unattended (both modes, tested with -r1); USB keyboard in the menu (-r2) | -r3 is flashed on the Lite and on the VisionFive 2 1.3B and boots the SSD; systemd-boot menu on HDMI and USB keyboard work on both |
| HDMI | - | yes | cannot be emulated | 1920x1080 at 60 Hz works |
| Wi-Fi | - | yes | cannot be emulated | WPA2 on 5 GHz works, WPA3 does not |
| Ethernet | - | yes | cannot be emulated | 1 Gbit/s link, about 1 % receive errors, see Known limits |
| HDMI audio | - | yes | cannot be emulated | works (tried by ear) |
| Video decoder (H.264, HEVC) | kernel patches 0062 to 0072, `wave511-jh7110-firmware` 1.0 | yes | cannot be emulated | works, output identical to the CPU decoder, see Video |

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

KWin 6.7.6 at 1920x1080 and 60 Hz, before and after Mesa patch 0129 and KWin patch 0002:

| Action | pictures/s before | after | GPU time per picture before | after |
|---|---|---|---|---|
| move a window | 31.7 | 57.7 | 29.9 ms | 14.6 ms |
| move a window without a frame | 45 | 59.5 | 20.8 ms | 9.8 ms |
| resize a window | 25 | 30.4 | 31.3 ms | 15.5 ms |
| scroll in a terminal | 39 | 47.7 | 22.1 ms | 6.9 ms |
| one blinking letter | - | - | 11.8 ms | 0.5 ms |

GPU time of drawing 1920x1080 RGBA8, before and after Mesa patch 0131:

| Drawing | before | after |
|---|---|---|
| one colour, opaque | 4.13 ms | 2.71 ms |
| texture, opaque | 5.56 ms | 4.43 ms |
| each blended layer, one colour | 9.87 ms | 2.05 ms |
| each blended layer, texture | 11.26 ms | 3.14 ms |
| each blended layer, texture with opacity | 11.61 ms | 4.24 ms |

SuperTuxKart 1.5, 640x480, lowest settings, track `abyss` with about 200,000 triangles per picture, average of two runs:

| Mesa | game | pictures/s |
|---|---|---|
| 136 patches | 1.5 | 17.0 |
| 144 patches | 1.5 | 24.8 |
| 144 patches | 1.5 with two local patches, not in this repository | about 28 |

## Video

Measured on the board, test videos with 30 pictures per second (4K: 24):

| Playback | Result |
|---|---|
| decoding 1080p H.264, without display | 178 pictures/s, CPU 42 |
| decoding 1080p HEVC, without display | 217 pictures/s, CPU 23 |
| mpv on the overlay plane, 1080p, window without a frame or full screen | 30 pictures/s on the screen |
| mpv on the overlay plane, 4K HEVC | 24 pictures/s on the screen |
| mpv, 1080p, window with a frame | 4 to 5 pictures/s on the screen |
| Firefox 162, H.264, hardware decoder | decodes 30 pictures/s, shows about 14 (1080p window), 17 (720p window), 9 (720p full screen) |
| Firefox 162, 1080p H.264, CPU only | decodes 16 pictures/s, shows none in time |

- The overlay plane needs `KWIN_USE_OVERLAYS=1` in the environment of KWin and mpv with `--vo=dmabuf-wayland
  --hwdec=v4l2m2m --vd-lavc-o=pixel_format=nv12`. Neither is part of the image yet.
- Firefox uses the decoder without any setting. It cannot decode VP9 and AV1; `media.mediasource.vp9.enabled=false`
  and `media.av1.enabled=false` make Firefox offer only H.264 to web sites.

## Known limits

- No suspend: the board did not wake up again, no reaction on the serial console or the network, the power had to be cut.
  Seen once on the VisionFive 2 1.3B, where Plasma suspended the idle board; waking it with the USB keyboard was not
  checked, the Lite was not tried. Cause open. `vf2lt-config-8` forbids suspend on both.
- Video decoder: 10-bit video and 4K H.264 made mpv hang. Use the CPU for them.
- HDMI output: 4K at 30 Hz or 1440p at 60 Hz at most (board specification, patch 0058).
- The start menu does not open by key before the first mouse click of a session (Wayland popup rules).
- No Bluetooth: the submitted AIC8800 driver only covers Wi-Fi.
- Boot text and the systemd-boot menu appear on the monitor from U-Boot 2026.10-r2 on, always with 1920x1080 at 60 Hz.
  A monitor that cannot show this mode stays dark until Linux starts. The factory U-Boot and -r1 use the serial port only.
- U-Boot looks for USB devices once at its start. A keyboard behind a KVM switch must be switched to the board by then,
  and it does not come back in the menu after switching away.
- The monitor sometimes finds no signal after Linux switches from 1920x1080 to 2560x1440: seen once at a boot and in the
  second of 10 planned restarts of SDDM, one monitor, one cable. The registers of the HDMI transmitter were the same with
  and without a picture. Pulling the cable for some seconds helped, switching the monitor off and on did not. Cause
  open (cable, signal strength, or too short a pause). `vf2lt-config-5` avoids it: the greeter uses 1920x1080, too.
- Ethernet receives with errors: about 1 % of the packets (`rx_errors`), 32 to 34 Mbit/s towards the board, 590 to 660
  from it (the PC was on Wi-Fi). Same with the factory U-Boot and with 2026.10-r1, so U-Boot is not the cause. Only one
  cable tried; next suspect is the RX delay of the YT8531 PHY in the device tree.
  These numbers are from before kernel patch 0061. With it the network works over the cable, not measured again.
- Ethernet failed once at boot with `Failed to reset the dma`: no cable, 2026.10-r1 started from RAM. `ip link set end0 down`
  and `up` brought it back; a later boot without a cable was fine. U-Boot 2026.10 itself also reported `EQOS_DMA_MODE_SWR
  stuck` once. Suspected, not proven: the PHY sleeps without a cable and stops the RX clock the reset needs.
- PowerVR Vulkan is marked experimental for this GPU in Mesa.

- An expired password cannot be changed in SDDM (it only reports a failed login). Therefore
  `vf2lt-first-login` asks for new passwords at the first graphical login; sshd is off until then.

## Changelog

- 2026-12-29: `vf2lt-config-8`: suspend is forbidden, see Known limits. SDDM uses the theme Schiefer; `kde-plasma/sddm-kcm`,
  its page in System Settings, is part of the image. The theme works on both boards. On the Lite, logind
  refuses suspend and hibernation with only the file of the package. No image was built with these changes yet.
- 2026-12-29: U-Boot 2026.10-r3 is flashed on the Lite, too, over SSH without a start from RAM before. One restart from the
  SPI flash: entry selected in the systemd-boot menu with the USB keyboard, system started without errors.
- 2026-12-29: U-Boot 2026.10-r3: a keyboard behind a KVM switch that comes up slowly works at the prompt and in the
  systemd-boot menu, no more flood of `WARN endpoint is halted` (patches 0006 and 0007, `docs/patches.md`). Tested on the
  VisionFive 2 1.3B, loaded over the serial line: keyboard found in 4 of 4 starts after a `reset`, `boot` typed at the
  prompt. Then flashed there. One start after power-on over the serial line and one from the SPI flash: countdown of the
  menu stopped with a key both times. The mouse behind the same switch was missing in 3 of the 4 starts after a `reset`;
  U-Boot does not need it. Not tested on the Lite.
- 2026-12-29: The same packages run on a VisionFive 2 1.3B with 8 GB (not Lite), image built with `VF2LT_BOARD`. Tested on
  the board, started from the microSD card by the factory U-Boot: Plasma login, HDMI picture, GPU (window test without
  errors), video decoder (H.264 and HEVC 1080p, output identical to the CPU decoder), 1.5 GHz, full CMA pool, USB, Wi-Fi
  stick RTL8192CU. Not tested: both Ethernet ports, HDMI audio, eMMC. New: `vf2lt-boot-2`,
  `vf2lt-config-7`, `sys-firmware/rtl8192cu-firmware`. Later moved to the NVMe SSD, with U-Boot 2026.10-r2 in the SPI
  flash.
- 2026-12-29: KDE Plasma with the global theme Schiefer is the default session, LXQt on KWin the second one
  (`vf2lt-config-6`). On the board after the login, without the theme: 1.08 GB of memory in use instead of 0.79 GB with
  LXQt, panel after 8.6 s instead of 5.5 s. Tested there with a new user: theme and panels at the first login, lock and
  unlock in both sessions, switch from LXQt to Plasma. The kernel log no longer mixes with the boot messages
  (`loglevel=4`). No image was built with these changes yet.
- 2026-12-29: Images built before this day contain the `.git` directory of the build host (reflog, list of private
  terms). Do not pass them on. `50-target.sh` now puts fresh clones into the image, `60-image.sh` checks it.
- 2026-12-29: Kernel patch 0077: the memory pool for display and video (CMA) may lie anywhere below 4 GiB. With KASLR the
  kernel was sometimes placed in the only allowed range, then 256 of 512 MiB were left: 9 of the 41 boots before. Now
  15 of 15 boots have the full pool, in 5 of them the kernel was in the old range. Video decoder with the pool at its
  new place: H.264 and HEVC up to 1080p, output identical to the CPU decoder.
- 2026-12-29: GPU resets when a program ends, kernel patch 0076. The driver took the memory of a program away while the GPU
  still worked for it. A test that kills itself during vertex work gave 66 resets in 15 runs, now none in 45; with 0.6 s
  of pixel work none in 24. With 7 s of work left there are still resets, the driver waits for 1 s only. The rare
  geometry resets with Firefox had the same signature; whether they are gone has to show in use.
- 2026-12-29: Kernel patch 0075, use after free of a fence in the GPU driver, seen once in `tools/desktop-test`. Found by
  reading the code, there is no test that triggers it. The kernel with both patches runs on the board.
- 2026-12-29: Mesa patches 0145 to 0148, faults of 0137, 0139, 0141 and 0142 found in a review, and an older one. New
  tests on the board: indices past the end of the buffer with attributes that end more than one stride after the start of
  their element (358 of 5568 values from foreign memory before, none after), `NMin`/`NMax` of `FMin`/`FMax` with NaN in Vulkan
  (33 of 160 wrong before, none after), vertex bindings without a buffer (crash before, zeros after). SuperTuxKart with a
  2560x1440 desktop: 20.4, 21.4 and 21.2 pictures/s with 144 patches, 20.7, 21.0 and 22.7 with 148.
- 2026-12-29: Random memory corruption found, kernel patch 0074. The PCIe bridge wrote a message of the NVMe drive to RAM
  at 0x60000000 on every exit of the link from L1, 16 bytes each time. Found through two crashes of SuperTuxKart whose
  memory showed the same 16 bytes at the start of a page. One read per second from the idle drive gave 42 and 40 writes
  in 40 s, none with L1 off. The kernel with the patch runs on
  the board: no write in 18 s with L1 on, 22 with the old register value for comparison, none after setting it back.
  Workaround for older kernels: write 0 to `/sys/bus/pci/devices/0001:01:00.0/link/l1_aspm`.
- 2026-12-29: Vertex work of the GPU, Mesa patches 0137 to 0144. SuperTuxKart 24.8 instead of 17.0 pictures/s. Checked:
  4096 results of `min`/`max` with NaN, infinity and signed zero, 200 random vertex layouts, indices behind the end of
  the buffers, frames of the game; glmark2 395 instead of 391 points.
- 2026-12-29: GPU resets while Firefox plays video, Mesa patch 0136. Uploads from a pixel buffer with an odd height read
  one row behind the buffer. Patch 0132 made that likely, as large buffers take this way since then. On the board
  1850x257 and 1850x259 RGBA8 faulted every time and don't any more, pictures compared. The check makes a 1920x1080
  upload from a buffer take 10.6 instead of 9.3 ms. Several minutes of video in many sizes and full screen: no such reset.
  Open: a rarer reset with a page fault in a geometry job at an address far outside of all mappings, also seen before
  0132. The two that were recorded came within 0.15 s of a change of the window size in Firefox.
- 2026-12-29: Mesa patches 0134 and 0135, wrong size and texels of textures. Firefox shows hardware decoded video in full
  size again; checked by reading back what its compositor draws for a test video with 16 fields. Known: up to 720p
  Firefox takes the colours of hardware decoded BT.709 video for BT.601, fields were up to 16 of 255 off.
- 2026-12-28: Faster texture uploads, Mesa patches 0132 and 0133: 1920x1080 RGBA8 from a buffer object 8.5 instead of
  180 ms, from memory 18.3 instead of 21.4 ms. Contents compared after 400 random uploads from memory, 40 through buffers
  and for buffer textures of up to 67108864 texels.
- 2026-12-28: Blending 3 to 5 times faster: Mesa patches 0130 and 0131. All combinations of 13 source and 12 destination
  factors, 3 equations, 4 formats and 3 shaders compared with the CPU: at most one step of 255 off.
- 2026-12-28: Faster desktop: Mesa patch 0129 and KWin patch 0002, numbers in GPU speed. Checked with a pixel test
  (scissor, depth, clears, several renders per job, 4x MSAA) and by comparing pictures with and without patch 0129.
- 2026-12-28: Hardware video: decoder driver and firmware, overlay plane (kernel patches 0062 to 0073, KWin patch 0001).
  Mesa patch 0128 fixes wrong colours of decoded video, checked with known colour patches: all within 1/255.
- 2026-12-28: Kernel patches 0059 and 0060 remove misleading HDMI, I2C and RTC errors from the boot log.
- 2026-12-27: `vf2lt-config-5`: the SDDM greeter uses 1920x1080 like the console, see Known limits. 10 of 10 restarts of
  SDDM with this resolution had a picture.
- 2026-12-27: `vf2lt-config-4`: transparent huge pages `always`, `vm.page-cluster=0`; zram uses lz4 instead of zstd
  (`/etc/systemd/zram-generator.conf`, written by `image/build/50-target.sh`). Measured on the board with small test
  programs: first use of 256 MiB takes 255 instead of 780 ms with 2 MiB pages, a random access 181 instead of 250 ns.
  4 KiB blocks of shared libraries: lz4 packs 46 MB/s and unpacks 110 MB/s (ratio 2.06), zstd 17 and 31 MB/s (2.34).
  The effect of `page-cluster` was not measured. All settings are active on the board. In practice the gain is small where
  computing dominates: Claude Code under box64 starts in 38.1 instead of 39.4 s (two pairs of runs, with and without THP).
  Changing the zram algorithm at run time: `swapoff` also stops the setup service, whose reset can fail with `Device or
  resource busy`. Then `echo 1 > /sys/block/zram0/reset` and `systemctl start dev-zram0.swap`, or reboot.
- 2026-12-27: U-Boot 2026.10-r2: console and systemd-boot menu on HDMI, USB keyboard, patches 0002 to 0005
  (`docs/patches.md`, section U-Boot). Tested on the board, loaded from the SSD by the flashed -r1: 10 of 10 Linux boots
  with a picture before patch 0005 was added, 5 of 5 with all patches. Then the background color was changed to black
  (no white flash after the menu); with this last version Linux came up in all boots, one of them with the resolution
  problem described in Known limits. Also tested: KVM switched away and back in the menu, boot without a monitor.
- 2026-12-27: Kernel 7.3.11 rebuilt with the HDMI drivers built in: text console after 1.2 s instead of 7.6 s. The GPU
  driver stays a module (needs its firmware from the root file system) and is ready 2 s before SDDM starts.
- 2026-12-27: Mainline U-Boot 2026.10-r1 replaces the factory U-Boot in the SPI flash. `-r1` switches on the power of the
  M.2 slot (`docs/patches.md`, section U-Boot). First started from RAM with `tools/uart-boot`, then flashed.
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
