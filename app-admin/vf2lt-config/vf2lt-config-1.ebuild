# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd
DESCRIPTION="VisionFive 2 Lite system configuration, SSD installer and helpers"
HOMEPAGE="https://wiki.gentoo.org/wiki/StarFive_VisionFive_2"
S="${WORKDIR}"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~riscv"
RDEPEND="
	net-misc/rsync
	sys-apps/gptfdisk
	sys-block/parted
	sys-fs/dosfstools
	sys-fs/e2fsprogs
	sys-fs/mtd-utils
"

src_install() {
	insinto /etc/sddm.conf.d
	newins "${FILESDIR}/sddm.conf" 50-vf2lt.conf
	insinto /usr/lib/environment.d
	doins "${FILESDIR}/90-vf2lt-gpu.conf"
	insinto /usr/lib/systemd/user/plasma-kwin_wayland.service.d
	newins "${FILESDIR}/kwin.conf" vf2lt.conf
	insinto /etc/xdg/autostart
	newins "${FILESDIR}/konsole-autostart.desktop" vf2lt-konsole.desktop
	systemd_dounit "${FILESDIR}/vf2lt-firstboot.service"
	dosbin "${FILESDIR}"/vf2lt-{grow-root,install-ssd,flash-spi}
	keepdir /var/lib/vf2lt
}
