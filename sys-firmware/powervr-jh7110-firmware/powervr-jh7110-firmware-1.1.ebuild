# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

COMMIT="8a58f81883f7be458daa34e418cc4079f995b279"
FW="rogue_36.50.54.182_v1.fw"
DESCRIPTION="PowerVR BXE-4-32 GPU firmware (StarFive JH7110) for drm/imagination"
HOMEPAGE="https://gitlab.freedesktop.org/imagination/linux-firmware"
BASE="https://gitlab.freedesktop.org/imagination/linux-firmware/-/raw/${COMMIT}"
SRC_URI="${BASE}/powervr/${FW} -> ${P}-${FW}
	${BASE}/LICENSE.powervr -> ${P}-LICENSE"
S="${WORKDIR}"
LICENSE="linux-fw-redistributable"
SLOT="0"
KEYWORDS="~riscv"
RESTRICT="mirror bindist"

src_unpack() { :; }

src_install() {
	insinto /lib/firmware/powervr
	newins "${DISTDIR}/${P}-${FW}" "${FW}"
	newdoc "${DISTDIR}/${P}-LICENSE" LICENSE.powervr
}
