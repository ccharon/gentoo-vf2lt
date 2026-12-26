# Patch inventory

As of 2026-12-26, based on `gentoo-kernel-7.3.11` and `mesa-26.3.2`.
OPV = <https://github.com/Opvolger/linux-drm-jh7110>, commit `e01f3244f21c` (directories
`linux-7.4-patches/` and `mesa/patches-26.3.0/`; its README documents many failure modes). Find mailing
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

0043/0044 are backports; review 0042 and 0048 whenever that series is updated.

Deliberately **not** included:
- OPV 0043 (GPU at 594 MHz): not validated for the JH7110S.
- OPV 0011/0019 (`supported_hdmi_ver` and related): depend on newer APIs.
- verisilicon fixes v3, blend and modifier patches: already in 7.3.11.
- `sifive_ccache: skip disabled nodes`: does not affect this board.

## Mesa (`patches/media-libs/mesa`), all from OPV

| No. | Purpose | Required |
|---|---|---|
| 0001 | kmsro entry for `verisilicon-dc` | yes |
| 0002 | share render target datasets | no |
| 0003 | double free with dynamic rendering | recommended |
| 0004 | reuse the SPM scratch buffer | no |
| 0005 | scaled 8/16-bit vertex formats | recommended (Zink) |
| 0006 | larger initial free list (64 MiB) | no |
| 0007 | `PVR_NO_ROBUST_BUFFER_ACCESS` switch (not set) | no |

## KWin

No patch needed. OPV carries "check supported blend mode" for 6.3.6; `kwin-6.7.6` already checks it
(`drm_pipeline.cpp`, `hasEnum(PreMultiplied)`). Escape hatch for a black screen: `KWIN_DRM_NO_AMS=1`.

## kscreenlocker (`kde-plasma/kscreenlocker`, overlay fork)

`fallback-without-plasma-workspace.patch` (**local**): removes the "switch user" button from the
built-in lock screen, whose QML module lives in `plasma-workspace`.

## Done

(List removed patches here with the date and the version that contains them.)
