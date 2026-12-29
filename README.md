# gentoo-vf2lt

Gentoo for the StarFive VisionFive 2 Lite (JH7110S): Portage overlay, kernel and Mesa patches,
Portage configuration and the scripts used to build the image.

- Maintenance and updates: [AGENTS.md](AGENTS.md)
- Patches and their origin: [docs/patches.md](docs/patches.md)
- Tested state: [docs/status.md](docs/status.md)
- Screenshots from boot to desktop: [docs/screenshots](docs/screenshots/README.md)

![KDE Plasma with Schiefer](docs/screenshots/8-plasma-schiefer.png)

To use it as an overlay (`/etc/portage/repos.conf/vf2lt.conf`):

    [vf2lt]
    location = /var/db/repos/vf2lt
    masters = gentoo

    ln -s /var/db/repos/vf2lt/patches /etc/portage/patches

Our own files are GPL-2; patches carry the license of the project they apply to.
