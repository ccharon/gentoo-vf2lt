# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd tmpfiles udev
DESCRIPTION="VisionFive 2 (Lite) system configuration, SSD installer and helpers"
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
	doenvd "${FILESDIR}/90vf2lt"

	# Plasma is the default session, with the global theme Schiefer
	insinto /etc/xdg
	doins "${FILESDIR}/kdeglobals"
	insinto /usr/lib/systemd/user/plasma-kwin_wayland.service.d
	newins "${FILESDIR}/plasma-kwin.conf" 50-vf2lt.conf
	# Plasma has its own Bluetooth applet; it starts autostart entries as units, LXQt does not
	dosym /dev/null /etc/systemd/user/app-blueman@autostart.service

	# LXQt on KWin is the second session
	dobin "${FILESDIR}/vf2lt-lxqt"
	insinto /usr/share/wayland-sessions
	doins "${FILESDIR}/vf2lt-lxqt.desktop"
	insinto /etc/xdg/lxqt
	newins "${FILESDIR}/lxqt-session.conf" session.conf
	doins "${FILESDIR}/lxqt.conf"
	newins "${FILESDIR}/lxqt-power.conf" power.conf
	doins "${FILESDIR}/lxqt-powermanagement.conf"
	insinto /usr/lib/systemd/user/plasma-xdg-desktop-portal-kde.service.d
	newins "${FILESDIR}/portal-kde.conf" vf2lt.conf
	insinto /etc/xdg/xdg-desktop-portal
	doins "${FILESDIR}/lxqt-portals.conf"
	insinto /etc/xdg/autostart
	doins "${FILESDIR}"/{vf2lt-activation-env,vf2lt-first-login,vf2lt-first-mode}.desktop
	dobin "${FILESDIR}"/vf2lt-first-{login,mode}
	insinto /usr/share/vf2lt
	doins "${FILESDIR}/sddm-state.conf"

	# global shortcuts of the LXQt session: on Wayland only KWin can provide them, the LXQt ones are inactive
	insinto /usr/share/kglobalaccel
	doins "${FILESDIR}"/shortcuts/*.desktop

	insinto /etc/xdg
	doins "${FILESDIR}/kwinrc"
	insinto /usr/lib/NetworkManager/conf.d
	newins "${FILESDIR}/nm-wifi.conf" 50-vf2lt-wifi.conf
	newtmpfiles "${FILESDIR}/cpufreq.conf" vf2lt-cpufreq.conf
	newtmpfiles "${FILESDIR}/thp.conf" vf2lt-thp.conf
	insinto /usr/lib/sysctl.d
	newins "${FILESDIR}/sysctl.conf" 60-vf2lt.conf
	insinto /usr/lib/systemd/sleep.conf.d
	newins "${FILESDIR}/sleep.conf" 50-vf2lt.conf
	udev_dorules "${FILESDIR}/72-vf2lt-udmabuf.rules"

	# same look for GTK programs
	insinto /etc/xdg/gtk-3.0  # /etc/gtk-3.0/settings.ini belongs to gtk+
	newins "${FILESDIR}/gtk-settings.ini" settings.ini
	insinto /etc/xdg/gtk-4.0
	newins "${FILESDIR}/gtk-settings.ini" settings.ini
	insinto /etc/dconf/profile
	newins "${FILESDIR}/dconf-profile" user
	insinto /etc/dconf/db/local.d
	newins "${FILESDIR}/dconf-defaults" 00-vf2lt

	# startlxqtwayland derives the keyboard layout from LANG unless this file exists
	insinto /etc/skel/.config
	doins "${FILESDIR}/kxkbrc"

	systemd_dounit "${FILESDIR}"/{vf2lt-firstboot,log-tty12}.service
	dosbin "${FILESDIR}"/vf2lt-{grow-root,install-ssd,flash-spi}
	keepdir /var/lib/vf2lt
}

pkg_postinst() {
	tmpfiles_process vf2lt-cpufreq.conf vf2lt-thp.conf
	udev_reload
	if [[ -z ${ROOT} ]] && type -P dconf >/dev/null; then
		dconf update
	fi
}

pkg_postrm() {
	udev_reload
}
