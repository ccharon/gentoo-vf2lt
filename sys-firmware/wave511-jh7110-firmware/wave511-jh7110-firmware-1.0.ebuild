# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

COMMIT="70e7c10de57195237ee4ae95f3c87637a39429b0"
LICENSE_COMMIT="b60da16be1b36453aa46599889c28310fd148fb8"
FW="wave511_dec_fw.bin"
DESCRIPTION="Chips&Media Wave511 video decoder firmware (StarFive JH7110)"
HOMEPAGE="https://github.com/starfive-tech/buildroot"
BASE="https://raw.githubusercontent.com/starfive-tech"
# StarFive publishes the license next to the older firmware (chagall.bin) of the same decoder
SRC_URI="${BASE}/buildroot/${COMMIT}/package/starfive/wave511/${FW} -> ${P}-${FW}
	${BASE}/soft_3rdpart/${LICENSE_COMMIT}/wave511/firmware/LICENSE.txt -> ${P}-LICENSE.txt"
S="${WORKDIR}"
LICENSE="ChipsMedia-JH7110"
SLOT="0"
KEYWORDS="~riscv"

src_unpack() { :; }

src_install() {
	# Path expected by the wave5 kernel driver (kernel patch 0063, "Support the Wave511")
	insinto /lib/firmware/cnm
	newins "${DISTDIR}/${P}-${FW}" "${FW}"
	# The license has to accompany the binary: next to it, where no cleanup of /usr/share/doc removes it
	newins "${DISTDIR}/${P}-LICENSE.txt" LICENSE.wave511
}
