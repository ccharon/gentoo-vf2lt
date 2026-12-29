# Patch inventory

As of 2026-12-28, based on `gentoo-kernel-7.3.11` and `mesa-26.3.2`.
OPV = <https://github.com/Opvolger/linux-drm-jh7110>, commit `e01f3244f21c` (directories
`linux-7.4-patches/` and `mesa/patches-git9a2b374/`; its README documents many failure modes). Find mailing
list series at `https://lore.kernel.org/all/<Message-ID>/`; `b4 am <Message-ID>` fetches the
latest revision.

## Kernel (`patches/sys-kernel/gentoo-kernel`)

| No. | Purpose | Source | Drop when |
|---|---|---|---|
| 0001 | VOUT pixel clock may change the PLL rate | mainline commit `af384d6e0573` | backported to 7.3.y |
| 0002–0006 | HDMI PHY (Innosilicon JH7110) | series v8, `20261124-jh7110-inno-hdmi-phy-v8-0-5e3008122cba@samsung.com` | in the kernel series used |
| 0007–0010 | RTC driver and DT node | series v4, `20261219155654.97927-2-oo.hehir@gmail.com` | same |
| 0011 | keep the status LED on | `20261106184055.3891621-1-oo.hehir@gmail.com` | same |
| 0012–0014 | AIC8800D80 Wi-Fi driver (SDIO) | linux-wireless v6, `6aa3bcf088f409c6d9f35dade3205d0bd62419df.1797474519.git.yanli.yang@bedmex.com` | same |
| 0015 | request the DC IRQ after vblank init | `20261214082902.2496948-1-yuanfuxie@stu.pku.edu.cn` | same |
| 0016, 0049–0051 | XPbmtUC erratum: uncached mappings for non-coherent DMA | OPV 0025–0028 | mainline |
| 0017–0025 | PowerVR: allow BXE-4-32, clocks/reset, stability | OPV 0030–0038 | mainline |
| 0026 | dw-axi-dmac: stop log flooding | OPV 0039 | mainline |
| 0027, 0053, 0054 | HDMI audio | OPV 0040–0042 | mainline |
| 0028 | GPU: geometry does not wait for the fragment job | OPV 0044 | mainline |
| 0029 | DC8200: upscaling on the primary plane | OPV 0045 | mainline |
| 0030–0041, 0043–0047 | HDMI controller, VOUT/HDMI subsystem, DT | series v9, `20261202-jh7110-clean-send-v9-1-6e546abf0ee8@samsung.com` | in the kernel series used |
| 0052 | GPU node in the DT | OPV 0029 | mainline |
| 0042 | creates `drivers/soc/starfive`, absent in 7.3 | **local** | together with 0043/0044 |
| 0048 | drops `supported_hdmi_ver`, API absent in 7.3 | **local** | from 7.4 on |
| 0055 | Lite DT: Wi-Fi reset/`mmc-pwrseq`, HDMI audio | **local**, untested on the board | upstream DT has Wi-Fi |
| 0056 | `riscv_alternative_fix_offsets` with the 7.3 prototype | **local** | from 7.4 on |
| 0057 | Wi-Fi: cfg80211 key API with `bool pairwise` | **local** | the series needs `enum nl80211_key_type` |
| 0058 | HDMI: reject modes above 297 MHz (4K60: not specified, no scrambling in the driver) | **local** | the bridge driver limits or supports it itself |
| 0059 | HDMI: no bogus I2C device for `ports`, removes two errors from the boot log | **local**, tested on the board | fixed in the bridge driver |
| 0060 | RTC: an unset clock at boot is information, not an error | **local**, tested on the board | same in the RTC core |
| 0061 | LAN: wait up to 3 s for the DMA reset | **local**, value from StarFive `e9eb75b4dc`, compiled, untested on the board | same in mainline |
| 0062–0072 | video decoder: Wave511 (H.264, HEVC) in the `wave5` driver, DT node, fixes for power saving, seeking and the end of a video | <https://github.com/jtpsinc/jh7110-video-ubuntu-24.04>, commit `54352e372b80`, for 7.4-rc7 and tested there on a VisionFive 2 v1.3B; 0067: context adapted to 7.3 | mainline supports the JH7110 |
| 0073 | DC8200: overlay plane for video (NV12, I420, P010 and others, scaling). KWin 6.7 uses it only with `KWIN_USE_OVERLAYS=1` | <https://github.com/jtpsinc/jh7110-smooth-video-ubuntu-24.04>, commit `e041918a0495`; ported to 7.3 | mainline has the plane |
| 0074 | PCIe: the host bridge no longer writes received messages to RAM. An SK hynix BC901 sends one on every exit from L1, and each overwrote 16 bytes at 0x60000000 | **local**, tested on the board, 22 writes in 18 s without it, 0 with it | mainline has the fix |
| 0075 | GPU driver: get the CCCB fence of a job under its lock; two cores could use and free it at the same time | **local**, warning `refcount_t: addition on 0; use-after-free` seen once while moving windows | mainline has the fix |
| 0076 | GPU driver: wait up to 1 s for the GPU before the memory of a closed file is unmapped | **local**, tested on the board: 15 programs killed during vertex work gave 66 GPU resets, now 45 give none. Jobs that need longer than 1 s still fault | mainline has a fix |
| 0077 | Device tree: the 512 MiB CMA pool may lie anywhere below 4 GiB. With KASLR the kernel image was sometimes placed in the only allowed range, then just 256 MiB were left (9 of 41 boots) | **local**, tested on the board: 15 boots with KASLR, the full pool each time, 5 of them with the kernel in the old range | mainline has a fix |

0043/0044 are backports; review 0042 and 0048 whenever that series is updated.

Deliberately **not** included:
- OPV 0043 (GPU at 594 MHz): not validated for the JH7110S.
- OPV 0011/0019 (`supported_hdmi_ver` and related): depend on newer APIs.
- verisilicon fixes v3, blend and modifier patches: already in 7.3.11.
- `sifive_ccache: skip disabled nodes`: does not affect this board.

## KWin (`patches/kde-plasma/kwin`)

| No. | Purpose | Source | Required |
|---|---|---|---|
| 0001 | show video on the overlay plane of kernel patch 0073, for windows without a frame and in full screen; only active with `KWIN_USE_OVERLAYS=1` | **local**, for 6.7.6 | performance |
| 0002 | use the corner shader and blending only in the parts of a window that need them, not in the whole window | **local**, for 6.7.6 | performance |

## Mesa (`patches/media-libs/mesa`)

125 patches of the PowerVR performance work plus 23 local patches (from 0126), ported from Mesa main `9a2b374656d` (the
commit both sources are written for) to the release 26.3.2. Without them a full-HD copy on the GPU takes more
than 100 ms and the desktop is barely usable. The commit message of each patch explains what it does.

| No. | Purpose | Source | Required |
|---|---|---|---|
| 0001-0105 | Vulkan driver `pvr`, shader compiler `pco`, a little zink/kopper/WSI: correct limits, better code, frame buffer compression (TFBC), caches, fewer CPU waits | AYJ 0001-0105 | performance; many fixes |
| 0106 | kmsro entry for `verisilicon-dc` | OPV-M 0001 | **yes**, no accelerated display without it |
| 0107 | double free with dynamic rendering | OPV-M 0002 | yes |
| 0108 | scaled 8/16-bit vertex formats | OPV-M 0003 | recommended (zink) |
| 0109 | switch `PVR_NO_ROBUST_BUFFER_ACCESS` (we do not set it) | OPV-M 0004 | no |
| 0110 | share render target datasets per size | OPV-M 0005 | yes: the firmware heap runs full without it and the GPU hangs for all programs |
| 0111 | ignore sample shading when single-sampled | OPV-M 0007 | performance |
| 0112, 0113 | varying interpolation without explicit fences, in one instruction | OPV-M 0008, 0009 (= AYJ 0385, 0384) | performance, about 2 %; first suspects for GPU hangs |
| 0114, 0115 | allocate window buffers on the display device, so that KWin can scan them out directly | OPV-M 0010, 0011 | performance |
| 0116-0124 | descriptor checks, submit without CPU waits, pipeline cache, allocation reuse | OPV-M 0012-0020 | performance |
| 0125 | zink: reset finished batches in a job of their own | OPV-M 0021 | performance |
| 0126 | keep the numbers of the NIR intrinsics stable, see the trap below | **local** | **yes** |
| 0127 | adapt the series to code that is new in Mesa 26.3, see "Silent conflicts" | **local** | **yes**, KWin crashes without it |
| 0128 | honour the plane offset of imported dma-bufs; NV12 from the video decoder had wrong colours whenever the GPU drew it | **local** | **yes** for hardware video |
| 0129 | leave tiles without geometry alone when a render loads and stores the same image; `PVR_PROCESS_EMPTY_TILES=1` restores the old behaviour | **local** | performance, about half of the GPU time of KWin |
| 0130 | keep instruction groups within the four instruction cache words the GPU decodes at once; longer ones lost their results depending on the address | **local** | **yes** with 0131 |
| 0131 | blending and packing of 8-bit colours in one instruction (F16SOP), encoding below; `PCO_DEBUG=no_f16sop` restores the old behaviour | **local** | performance, a blended layer takes 2.1 instead of 9.9 ms |
| 0132 | buffer views of up to 64 Mi instead of 65536 texels, so that uploads from pixel buffer objects are done by the GPU | **local** | performance, 1920x1080 from a buffer takes 9 instead of 180 ms |
| 0133 | texture uploads load a word of every cache line of a 1 KiB block before copying it | **local** | performance, the copy takes 18 % less time |
| 0134 | `textureSize()`, levels and layer limit of linear images: the texture state has another layout for them, the size came out halved | **local** | **yes**, Firefox showed hardware decoded video in the upper left quarter only |
| 0135 | `texelFetch()` from combined image/samplers uses the point sampler; it returned the average of four texels with linear filtering | **local** | **yes**, wrong pictures |
| 0136 | reads of buffer textures are limited to the buffer; the hardware only checks the 8192 texels wide image behind it | **local** | **yes** with 0132, uploads from a buffer with an odd height read one row too many: page fault, GPU context lost |
| 0137 | adjacent vertex attributes of one binding are fetched with one DMA | **local** | performance, a triangle with 4 attributes takes 21.5 instead of 29.4 cycles |
| 0138 | Zink keeps interleaved attributes in one binding on PowerVR | **local** | performance, needed for 0137 with OpenGL |
| 0139 | 32 instead of 16 vertices per task if a vertex has at most 8 output words (BXE-4-32 only since 0147) | **local** | performance |
| 0140 | Zink compares the whole key of vertex shader variants; padding and unsupported formats were left out | **local** | **yes**, wrong attributes now and then |
| 0141 | the last vertex DMA checks its index with a comparison instead of an extra empty DMA per vertex | **local** | performance, about 1.4 cycles per triangle |
| 0142 | `min`/`max` that keep a number if the other operand is NaN take 1 or 2 instead of 5 instructions | **local** | performance, pixel shaders up to 28 % shorter |
| 0143 | instructions are also paired across selects, comparisons and logic | **local** | performance, 1 to 3 % shorter shaders |
| 0144 | vertex attributes with an instance divisor share their temporary registers in the PDS program | **local** | **yes**, a program with 8 or more of them hung in an endless loop |
| 0145 | exact last index for vertex fetches past the end of a buffer | **local** | **yes** with 0137 and 0141, indices past the end read foreign memory if an attribute ends more than one stride after the start of its element |
| 0146 | `fmin`/`fmax` don't return NaN if one operand can't be NaN | **local** | **yes** with 0142, wrong results in Vulkan shaders that mix `FMin` and `NMin` |
| 0147 | limits 0139 to the BXE-4-32, the only GPU it was tested on | **local** | no, for other GPUs |
| 0148 | vertex bindings without a buffer (`nullDescriptor`) read zeros | **local** | **yes**, `vkCmdBindVertexBuffers()` with a null handle crashed the program |

AYJ = <https://github.com/ayiejosh/a733-powervr-fex>, `mesa/open-driver-series`, commit `fd50d1520d11`, MIT
license, written for the BXM-4-64 of the Allwinner A733. OPV-M = directory `mesa/patches-git9a2b374` of OPV
(same commit as above). OPV applies AYJ first, then OPV-M; the order matters.

Left out on purpose:
- OPV-M 0006 (zink storeOp without tc info): contained in 26.3.2, git dropped it as already applied.
- OPV-M 0022 (`ZINK_ASYNC_PRESENT`): optional, off by default, and it conflicts with the reworked present code
  of zink in 26.3.
- AYJ 0300-0302 and 0386: OPV had a build with these plus 0384/0385 that hung the board in 2 of 2 runs.
  0384 and 0385 came back one by one later and ran fine; the others never did (0386 also brought no gain).
- AYJ 0270-0294 (transform feedback): Mesa 26.3 has its own implementation.

### Changes made while porting to 26.3.2

`git rebase` stopped at the patches below. Everywhere else git merged without help. "Both" means that upstream
and the patch added independent code at the same place and both were kept.

| Patch | File | Resolution |
|---|---|---|
| 0001 | `pvr_arch_pipeline.c` | both (`image_sliced_view_of_3d` and a comment) |
| 0001 | `pvr_physical_device.c` | keep upstream `transformFeedback = true`, take `bufferDeviceAddress = true` |
| 0002, 0004, 0019 | `zink_kopper.c`, `zink_batch.c` | both; the timing code goes around the new swapchain lock |
| 0037, 0039, 0040, 0070 | `pco_nir.c` | only `max_unroll_iterations` changes, upstream's new `lower_uadd_carry`/`lower_usub_borrow` stay |
| 0074 | `pvr_arch_device.c`, `pvr_device.h` | both; the dataset cache is destroyed after the dummy render target |
| 0082, 0087 | `pvr_arch_cmd_buffer.c` | both; the order of the push descriptor flush needs 0127, see below |
| 0099 | `pvr_cmd_buffer.h` | both (transform feedback state and pending clears) |
| 0120 | `pvr_arch_job_render.c` | keep upstream's `else if (rt_dataset != device->dummy_rt.rt_dataset)`, add the ring step to the branch before it |
| 0121 | `pvr_arch_pipeline.c` | both (pipeline flags, then the `memset` calls) |
| 0125 | `zink_batch.c` | split `submit_queue()` after upstream's new `submitted_batches` counter; without a submit thread the reset runs after `submit_lock` is released |

### Silent conflicts (fixed in 0127)

A clean merge proves nothing here: the series relies on internals of the driver that upstream changes at the same
time. After every port look at what upstream added to `src/imagination` since the old base
(`git diff mesa-$OLD mesa-$NEW -- src/imagination`) and check it against these assumptions of the series:

| Assumption | Patch | What broke with 26.3 |
|---|---|---|
| `pco_data` can be copied byte by byte into the pipeline cache | 0121 | the new pointer `vs.xfb_info` would dangle after loading; such pipelines are no longer stored |
| no render target dataset is created before the dataset cache exists | 0074 | the new dummy render target in `vkCreateDevice` crashed every program; the cache is initialized earlier |
| `set->layout` and `set->mapping` of a bound descriptor set are valid when a draw is recorded | 0100, 0118 | push descriptors are filled in only by `pvr_flush_push_descriptors()`; KWin crashed in `pvr_desc_checks_fail()` when windows opened or moved. The flush now runs first in `pvr_validate_draw_state()` |
| every image written into a set is noted in that set | 0099 | push descriptors are written through a temporary set; the real one now counts as "may read any image" |
| every draw calls `pvr_clear_fold_note_reads()` before `pvr_validate_draw_state()` | 0099 | the new `vkCmdDrawIndirectByteCountEXT` did not |

### Trap: `dev-util/mesa_clc` must match

Gentoo builds the tools `mesa_clc` and `vtn_bindgen2` as a separate package. `vtn_bindgen2` writes the library
`pco_usclib` as serialized NIR in which every intrinsic is a plain number, and the numbers follow the
alphabetical order of the names in `nir_intrinsics.py`. A patch that adds an intrinsic in the middle shifts all
later numbers. An unpatched `mesa_clc` (for example from the binhost) then produces wrong GPU code **without any
build error**. AYJ 0087 adds `load_desc_checks_pco`; 0126 renames it to `zz_desc_checks_pco`, which sorts last,
so the unpatched `mesa_clc` stays correct. 0131 adds `zz_f16sop_u8mad_pco` for the same reason. Check this after every change to `nir_intrinsics.py`:

```sh
# in the patched Mesa tree; ORIG = the unpatched one. Allowed: new names after all others, and the
# line nir_last_intrinsic. Anything else needs the same patch in patches/dev-util/mesa_clc.
for t in "$ORIG" .; do (cd "$t/src/compiler/nir" && python3 nir_intrinsics_h.py --out /tmp/$(echo "$t" | md5sum | cut -c1-6).h); done
diff /tmp/*.h
```

### Encoding of F16SOP

Imagination's public instruction set reference describes this instruction, but not its bits, and Mesa has only a `TODO`.
Two complete encodings are in <https://github.com/joakimeriksson/sbc-emu> (`F16SOP_CONFIGS`, recorded from Imagination's
driver). The rest was found by running about 640 variations of them on the board with known inputs and fitting the
results; none of them made the GPU hang. The instruction has 14 bytes. In the MAD mode each channel c = 0 to 3 is
`a * e + v`.

A source is selected by 5 bits, the fifth one (0x10) is stored apart:

| Value | Source | Value | Source |
|---|---|---|---|
| 00, 01 | S0, F16 low, high | 0a, 0b | S1, F16 low, high |
| 02 | S1, F32 | 0c, 0d | S4, F16 low, high |
| 03, 04 | S2, F16 low, high | 10, 11 | S5, F16 low, high |
| 05, 06 | S3, F16 low, high | 12, 13, 14 | S0, S2, S3, F32 |
| 07, 08 | S4, S5, F32 | 18 to 1b | S0, U8 byte 0 to 3 |
| 09 | zero | | |

| Byte | Low nibble | High nibble |
|---|---|---|
| 0 | 0x94, the opcode | |
| 1, 2 | e of channel 0, 1 | e of channel 2, 3 |
| 3 | e: 1 - x | v: floor |
| 4 | 7: two F16 pairs in w0, w1; 6: U8 in w0, S0 is copied to w1. Bit 3: v 0x10 of channel 1 | v: clamp |
| 5 | clamp the result | bits 4, 5: clamp e of channel 0, 2. Bit 6: set. Bit 7: v 0x10 of channel 3 |
| 6, 7 | a of channel 0, 1 | a of channel 2, 3 |
| 8 | e: negate | bits 4, 5: v 0x10 of channel 0, 2. Bits 6, 7: clamp e of channel 1, 3 |
| 9 | a: absolute | e: absolute |
| 10 | a: 0x10 | e: 0x10 |
| 11, 12 | v of channel 0, 1 | v of channel 2, 3 |
| 13 | v: absolute | v: negate |

The flag nibbles have one bit for each channel, in the order 0, 2, 1, 3 from the lowest bit. The modes with two products
for each channel (sum of products) are not decoded.

### Switches for finding a fault

Environment variables that turn single features off, for one program or in `sddm.conf`/`vf2lt-lxqt`:
`PVR_NO_RT_RING` (0120), `PVR_NO_PIPELINE_CACHE` (0121), `PVR_NO_SHARED_MEM_MAPPING` (0123),
`PVR_NO_WSI_DISPLAY_ALLOC` (0114), `PVR_NO_SCANOUT_ALLOC` (0115), `PVR_NO_ALT_FS_UNCHECKED` (0118),
`PCO_DEBUG=no_f16sop` (0131; compiled shaders are cached, so also set `MESA_SHADER_CACHE_DISABLE=1` and
`PVR_NO_PIPELINE_CACHE=1`).
The `*_TRACE`, `*_TIMING` and `PVR_SUBMIT_MIX` variables only print.

Board hangs and silent resets: OPV saw some with this patch set. No kernel message, also when idle; the author
finally attributed them to the power supply of that board. If this board does the same, first use another power
supply, then return to the unaccelerated set (`git log -- patches/media-libs/mesa`, the 7 patches before this
port), and only then bisect, starting with 0112 and 0113.

## U-Boot (`patches/sys-boot/u-boot-vf2lt`)

| No. | Purpose | Source | Drop when |
|---|---|---|---|
| 0001 | power for the M.2 slot: `pcie_starfive_jh7110` enables `vpcie3v3-supply` (GPIO 27) | local | the driver in mainline handles `vpcie3v3-supply` |
| 0002 | HDMI frame buffer (1920x1080 at 60 Hz) for the U-Boot console and the systemd-boot menu, USB keyboard as input, frame buffers in RAM reserved in the EFI memory map | local driver, register sequences from the U-Boot sources of StarFive (`sf_vop.c`, `sf_hdmi.c`) | mainline U-Boot has a display driver for the JH7110 |
| 0003 | xHCI: isochronous endpoints are not configured; a camera at the same hub kept the keyboard from working | local | mainline skips them |
| 0004 | wait 3 s instead of 1 s for USB devices behind hubs (KVM switch); costs about 2 s per boot | local | the keyboard is found without it |
| 0005 | xHCI: polling an idle keyboard waits 10 ms instead of 5 s; robust abort of a transfer | local | mainline honours `nonblock` in the xHCI driver |
| 0006 | xHCI: resume a halted control endpoint, as for bulk transfers; removes a flood of `WARN endpoint is halted` | local | mainline does the same |
| 0007 | USB hub: do not scan a port again that works; wait for devices that go away and come back (keyboard behind a KVM switch) | local | keyboard works in the boot menu without it |

Without 0001 U-Boot 2026.10 finds the PCIe bridge but no NVMe drive, and the board does not boot from the SSD. QEMU cannot
show this. Found on the board: at the U-Boot prompt the drive answers in the configuration space only after
`gpio set 27` and a reset by `gpio clear 28`, `gpio set 28`. (`gpio` reads both pins back as 0 in any case.)
The patch also changes the defconfig (`DM_REGULATOR`, `DM_REGULATOR_FIXED`).

Stopping the display (0002): the plane of the DC8200 must be switched off with a commit and a valid address (`0x1cc0` =
`0x1000`), then one frame of waiting, then the panel, and only then resets, clocks and power. Otherwise the memory port
of the controller hangs until the SoC is reset, and the screen stays black under Linux, which does not reset the
controller. Sign of it: register `0x252c` is 0 (`/sys/kernel/debug/regmap/29400000.display/registers`). Measured in a
loop in U-Boot, each after a fresh reset: 0 of 60 bad with this order, 60 of 60 bad with each of three shorter ones.

## KWin

No patch needed. OPV carries "check supported blend mode" for 6.3.6; `kwin-6.7.6` already checks it
(`drm_pipeline.cpp`, `hasEnum(PreMultiplied)`). Escape hatch for a black screen: `KWIN_DRM_NO_AMS=1`.

### No udmabuf (`72-vf2lt-udmabuf.rules` in `vf2lt-config`)

Symptom: thin black dashes that appear and vanish whenever the screen changes. Each is one CPU cache line (64 bytes: 16
pixels wide, one row high, aligned).

- KWin wraps the shared memory of software-rendered windows in a dma-buf (`/dev/udmabuf`, `ShmClientBuffer`) and lets
  the GPU read it without a copy. It does ask for the cache flush with `DMA_BUF_IOCTL_SYNC`.
- The kernel flushes for the udmabuf misc device (`dma_sync_sgtable_for_device()` in `drivers/dma-buf/udmabuf.c`).
  That device has no device tree node, so no `dma-noncoherent`, and riscv defaults to coherent
  (`ARCH_DMA_DEFAULT_COHERENT`): the flush does nothing. The GPU reads zeros where data is still in the CPU cache.
- KWin cycles through several buffers. A dash stays in one of them until the place is repainted, so mouse and keyboard
  only make it visible.

The udev rule takes the access away, KWin falls back to copying. Do not remove the rule before the kernel handles
udmabuf on non-coherent systems. Test: `getfacl /dev/udmabuf` shows no user entry, and
`ls -l /proc/$(pgrep -x kwin_wayland)/fd` does not list it. A proper fix belongs into the kernel (not written yet). Any
other program that shares CPU memory with the GPU through udmabuf would have the same problem.

## kscreenlocker (`kde-plasma/kscreenlocker`, overlay fork)

`fallback-without-plasma-workspace.patch` (**local**): removes the "switch user" button from the
built-in lock screen, whose QML module lives in `plasma-workspace`.

## Done

(List removed patches here with the date and the version that contains them.)
