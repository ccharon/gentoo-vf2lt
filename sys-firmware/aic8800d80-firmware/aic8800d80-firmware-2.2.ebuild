# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

COMMIT="70e7c10de57195237ee4ae95f3c87637a39429b0"
DESCRIPTION="AIC8800D80 SDIO Wi-Fi firmware for the VisionFive 2 Lite"
HOMEPAGE="https://github.com/starfive-tech/buildroot"
BASE="https://raw.githubusercontent.com/starfive-tech/buildroot/${COMMIT}/package/starfive/starfive-firmware/aic8800-sdio-wifi/aic8800D80"
SRC_URI="${BASE}/fmacfw_8800d80_u02.bin -> ${P}-fmacfw_8800d80_u02.bin
	${BASE}/aic_userconfig_8800d80.txt -> ${P}-aic_userconfig_8800d80.txt"
S="${WORKDIR}"
LICENSE="linux-fw-redistributable"
SLOT="0"
KEYWORDS="~riscv"
RESTRICT="mirror bindist"

src_unpack() { :; }

src_install() {
	# Path expected by the upstream driver submission (wifi: aic, v6)
	insinto /lib/firmware/aic/aic8800d80
	newins "${DISTDIR}/${P}-fmacfw_8800d80_u02.bin" fmacfw_8800d80_u02.bin
	newins "${DISTDIR}/${P}-aic_userconfig_8800d80.txt" aic_userconfig_8800d80.txt
}
