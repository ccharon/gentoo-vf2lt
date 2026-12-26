# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Boot glue for Gentoo on the VisionFive 2 Lite (U-Boot script, kernel-install hooks)"
HOMEPAGE="https://wiki.gentoo.org/wiki/StarFive_VisionFive_2"
S="${WORKDIR}"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~riscv"
RDEPEND="
	sys-kernel/installkernel[systemd,systemd-boot,uki,ukify]
	sys-apps/systemd[boot,ukify]
"
BDEPEND="dev-embedded/u-boot-tools"

src_compile() {
	mkimage -A riscv -O linux -T script -C none -n "Gentoo vf2lt" \
		-d "${FILESDIR}/boot.cmd" boot.scr || die
}

src_install() {
	insinto /usr/share/vf2lt/boot
	doins boot.scr "${FILESDIR}"/{boot.cmd,vf2_uEnv.txt}
	exeinto /usr/lib/kernel/install.d
	doexe "${FILESDIR}"/{50-vf2lt-dtb,95-vf2lt-fallback}.install
	insinto /etc/kernel
	newins - uki.conf <<-EOF
		[UKI]
		DeviceTree=/var/lib/vf2lt/board.dtb
		Cmdline=@/etc/kernel/cmdline
		OSRelease=@/etc/os-release
	EOF
}

pkg_postinst() {
	if [[ -d ${EROOT}/boot ]]; then
		cp "${EROOT}"/usr/share/vf2lt/boot/{boot.scr,vf2_uEnv.txt} "${EROOT}/boot/" || ewarn "/boot nicht beschreibbar"
	fi
}
