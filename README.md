# gentoo-vf2lt

Gentoo für das StarFive VisionFive 2 Lite (JH7110S): Portage-Overlay, Kernel- und Mesa-Patches,
Portage-Konfiguration und Skripte für den Imagebau.

- Pflege und Aktualisierung: [AGENTS.md](AGENTS.md)
- Patches mit Herkunft: [docs/patches.md](docs/patches.md)
- Getesteter Stand: [docs/stand.md](docs/stand.md)

Als Overlay einbinden (`/etc/portage/repos.conf/vf2lt.conf`):

    [vf2lt]
    location = /var/db/repos/vf2lt
    masters = gentoo

    ln -s /var/db/repos/vf2lt/patches /etc/portage/patches

Eigene Dateien stehen unter GPL-2; Patches unter der Lizenz des jeweiligen Projekts.
