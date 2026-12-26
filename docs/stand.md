# Stand

Letzte Änderung: 2026-12-26. Image im Bau.

| Komponente | Version | gebaut | QEMU | Board |
|---|---|---|---|---|
| Kernel | gentoo-kernel 7.3.11 + 57 Patches | ja, Probebau (GCC 14, Cross) | offen | offen |
| Mesa | 26.3.2 + 7 Patches | offen (Patches passen) | – | offen |
| Plasma / Qt | 6.7.6 / 6.12.1 | offen | offen | offen |
| U-Boot (SPI, optional) | 2026.10 + OpenSBI 1.8.1 | ja | – | offen |
| systemd-boot + UKI | aus sys-apps/systemd | offen | offen | offen |

## Bekannte Grenzen

- Kein Bluetooth: der eingereichte AIC8800-Treiber enthält nur WLAN.
- PowerVR-Vulkan gilt in Mesa für diese GPU als experimentell.
- Ob der Werks-U-Boot (2021.10) systemd-boot startet, ist auf dem Board noch zu bestätigen.

## Änderungsprotokoll

- 2026-12-26: Erstanlage. Patchsatz auf 7.3.11 portiert, Probebau erfolgreich.
