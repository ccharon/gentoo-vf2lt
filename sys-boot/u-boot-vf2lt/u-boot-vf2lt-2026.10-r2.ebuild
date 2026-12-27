# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

OPENSBI_PV="1.9"
inherit toolchain-funcs
DESCRIPTION="Mainline U-Boot + OpenSBI for the VisionFive 2 Lite SPI flash"
HOMEPAGE="https://docs.u-boot.org/en/latest/board/starfive/visionfive2.html"
SRC_URI="https://github.com/u-boot/u-boot/archive/refs/tags/v${PV}.tar.gz -> u-boot-${PV}.tar.gz
	https://github.com/riscv-software-src/opensbi/archive/refs/tags/v${OPENSBI_PV}.tar.gz -> opensbi-${OPENSBI_PV}.tar.gz"
S="${WORKDIR}/u-boot-${PV}"
LICENSE="GPL-2 BSD-2"
SLOT="0"
KEYWORDS="~riscv"
RESTRICT="strip"
QA_PREBUILT="*"
BDEPEND="
	app-alternatives/bc
	dev-lang/swig
	dev-libs/openssl
	dev-python/pyelftools
	dev-python/pyyaml
	dev-python/setuptools
	sys-apps/dtc
"

src_compile() {
	unset CFLAGS LDFLAGS CPPFLAGS
	emake -C "${WORKDIR}/opensbi-${OPENSBI_PV}" PLATFORM=generic FW_TEXT_START=0x40000000 CC="$(tc-getCC)"
	emake starfive_visionfive2_defconfig
	# mkeficapsule is unused and would need gnutls with PKCS#11
	scripts/config --disable TOOLS_MKEFICAPSULE || die
	emake olddefconfig
	# OpenSSL 4 removed the ENGINE API; only image signing in the host tools uses it, which we do not
	emake HOSTCFLAGS="-DOPENSSL_ENGINE_STUBS" OPENSBI="${WORKDIR}/opensbi-${OPENSBI_PV}/build/platform/generic/firmware/fw_dynamic.bin"
}

src_install() {
	insinto /usr/share/vf2lt/u-boot
	doins spl/u-boot-spl.bin.normal.out u-boot.itb
}

pkg_postinst() {
	elog "U-Boot was installed to ${EROOT}/usr/share/vf2lt/u-boot. It is NOT written to the"
	elog "SPI flash automatically; run 'vf2lt-flash-spi' deliberately to do that."
}
