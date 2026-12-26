# Patch-Inventar

Stand: 2026-12-26, Basis `gentoo-kernel-7.3.11`, `mesa-26.3.2`.
OPV = <https://github.com/Opvolger/linux-drm-jh7110>, Commit `e01f3244f21c` (dort `linux-7.4-patches/`
und `mesa/patches-26.3.0/`; ausführliche README zu Fehlerbildern). Mailinglisten-Serien über
`https://lore.kernel.org/all/<Message-ID>/` oder patchwork.kernel.org suchen; `b4 am <Message-ID>`
holt die neueste Fassung.

## Kernel (`patches/sys-kernel/gentoo-kernel`)

| Nr. | Zweck | Quelle | Entfällt, wenn |
|---|---|---|---|
| 0001 | VOUT-Pixeltakt darf die PLL-Rate ändern | Mainline-Commit `af384d6e0573` | in 7.3.y zurückportiert |
| 0002–0006 | HDMI-PHY (Innosilicon JH7110) | Serie v8, `20261124-jh7110-inno-hdmi-phy-v8-0-5e3008122cba@samsung.com` | Serie in der genutzten Reihe |
| 0007–0010 | RTC-Treiber samt DT | Serie v4, `20261219155654.97927-2-oo.hehir@gmail.com` | dito |
| 0011 | Status-LED bleibt an | `20261106184055.3891621-1-oo.hehir@gmail.com` | dito |
| 0012–0014 | WLAN-Treiber AIC8800D80 (SDIO) | linux-wireless v6, `6aa3bcf088f409c6d9f35dade3205d0bd62419df.1797474519.git.yanli.yang@bedmex.com` | dito |
| 0015 | DC-IRQ erst nach vblank-Init | `20261214082902.2496948-1-yuanfuxie@stu.pku.edu.cn` | dito |
| 0016, 0049–0051 | Erratum XPbmtUC: ungecachte Zuordnungen für nicht kohärenten DMA | OPV 0025–0028 | Mainline |
| 0017–0025 | PowerVR: BXE-4-32 zulassen, Takte/Reset, Stabilität | OPV 0030–0038 | Mainline |
| 0026 | dw-axi-dmac: Logflut unterdrücken | OPV 0039 | Mainline |
| 0027, 0053, 0054 | HDMI-Ton | OPV 0040–0042 | Mainline |
| 0028 | GPU: Geometrie wartet nicht auf Fragment-Job | OPV 0044 | Mainline |
| 0029 | DC8200: Hochskalieren auf der Primärebene | OPV 0045 | Mainline |
| 0030–0041, 0043–0047 | HDMI-Controller, VOUT-/HDMI-Subsystem, DT | Serie v9, `20261202-jh7110-clean-send-v9-1-6e546abf0ee8@samsung.com` | Serie in der genutzten Reihe |
| 0052 | GPU-Knoten im DT | OPV 0029 | Mainline |
| 0042 | legt `drivers/soc/starfive` an, fehlt in 7.3 | **eigen** | zusammen mit 0043/0044 |
| 0048 | `supported_hdmi_ver` entfernt, API fehlt in 7.3 | **eigen** | ab 7.4 |
| 0055 | Lite-DT: WLAN-Reset/`mmc-pwrseq`, HDMI-Ton | **eigen**, auf dem Board noch ungeprüft | Upstream-DT mit WLAN |
| 0056 | `riscv_alternative_fix_offsets` mit 7.3-Signatur | **eigen** | ab 7.4 |
| 0057 | WLAN: cfg80211-Schlüssel-API mit `bool pairwise` | **eigen** | wenn die Reihe `enum nl80211_key_type` verlangt |

0043/0044 sind Rückportierungen; beim Aktualisieren der Serie 0042 und 0048 mit prüfen.

Bewusst **nicht** übernommen:
- OPV 0043 (GPU mit 594 MHz): für den JH7110S nicht abgesichert.
- OPV 0011/0019 (`supported_hdmi_ver` u. a.): setzt neuere APIs voraus.
- verisilicon-Fixes v3, Blend- und Modifier-Patches: in 7.3.11 bereits enthalten.
- `sifive_ccache: skip disabled nodes`: betrifft dieses Board nicht.

## Mesa (`patches/media-libs/mesa`)

| Nr. | Zweck | Pflicht |
|---|---|---|
| 0001 | kmsro-Eintrag für `verisilicon-dc` | ja |
| 0002 | Render-Target-Datensätze teilen | nein |
| 0003 | doppelte Freigabe beim Dynamic Rendering | empfohlen |
| 0004 | SPM-Puffer wiederverwenden | nein |
| 0005 | skalierte 8/16-Bit-Vertexformate | empfohlen (Zink) |
| 0006 | größere Start-Freelist (64 MiB) | nein |
| 0007 | Schalter `PVR_NO_ROBUST_BUFFER_ACCESS` (nicht gesetzt) | nein |

Alle aus OPV `mesa/patches-26.3.0`.

## KWin

Kein Patch nötig. OPV führt für 6.3.6 „check supported blend mode“; `kwin-6.7.6` prüft das bereits
(`drm_pipeline.cpp`, `hasEnum(PreMultiplied)`). Notausgang bei schwarzem Bild: `KWIN_DRM_NO_AMS=1`.

## Erledigt

(Hier entfernte Patches mit Datum und der Version eintragen, die sie enthält.)
