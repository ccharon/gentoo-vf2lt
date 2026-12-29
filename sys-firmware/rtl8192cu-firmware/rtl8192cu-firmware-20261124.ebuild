# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Realtek RTL8188CU/RTL8192CU USB Wi-Fi firmware (part of linux-firmware)"
HOMEPAGE="https://gitlab.com/kernel-firmware/linux-firmware"
BASE="https://gitlab.com/kernel-firmware/linux-firmware/-/raw/${PV}"
SRC_URI="${BASE}/rtlwifi/rtl8192cufw_A.bin -> ${P}-rtl8192cufw_A.bin
	${BASE}/rtlwifi/rtl8192cufw_B.bin -> ${P}-rtl8192cufw_B.bin
	${BASE}/rtlwifi/rtl8192cufw_TMSC.bin -> ${P}-rtl8192cufw_TMSC.bin
	${BASE}/LICENSES/LICENCE.rtlwifi_firmware.txt -> ${P}-LICENCE.txt"
S="${WORKDIR}"
LICENSE="linux-fw-redistributable"
SLOT="0"
KEYWORDS="~riscv"
RESTRICT="mirror"
# the complete package holds the same files
RDEPEND="!sys-kernel/linux-firmware"

src_unpack() { :; }

src_install() {
	local f
	insinto /lib/firmware/rtlwifi
	for f in A B TMSC; do
		newins "${DISTDIR}/${P}-rtl8192cufw_${f}.bin" "rtl8192cufw_${f}.bin"
	done
	newdoc "${DISTDIR}/${P}-LICENCE.txt" LICENCE.rtlwifi_firmware.txt
}
