# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ECM_HANDBOOK="false"
ECM_TEST="false"
KDE_ORG_NAME="plasma-desktop"
KFMIN=6.26.0
QTMIN=6.11.2
inherit ecm plasma.kde.org

DESCRIPTION="Mouse, touchpad and keyboard settings pages of Plasma, without the Plasma session"

LICENSE="GPL-2"
SLOT="6"
KEYWORDS="~riscv"

COMMON_DEPEND="
	>=dev-qt/qtbase-${QTMIN}:6=[concurrent,dbus,gui,widgets,xml,X]
	>=dev-qt/qtdeclarative-${QTMIN}:6[widgets]
	>=dev-qt/qtsvg-${QTMIN}:6
	>=kde-frameworks/kcmutils-${KFMIN}:6
	>=kde-frameworks/kconfig-${KFMIN}:6
	>=kde-frameworks/kcoreaddons-${KFMIN}:6
	>=kde-frameworks/kdbusaddons-${KFMIN}:6
	>=kde-frameworks/kglobalaccel-${KFMIN}:6
	>=kde-frameworks/kguiaddons-${KFMIN}:6
	>=kde-frameworks/ki18n-${KFMIN}:6
	>=kde-frameworks/kio-${KFMIN}:6
	>=kde-frameworks/knotifications-${KFMIN}:6
	>=kde-frameworks/kwindowsystem-${KFMIN}:6[X(-)]
	>=kde-frameworks/kxmlgui-${KFMIN}:6
	>=kde-plasma/kwin-${KDE_CATV}:6
	>=kde-plasma/libplasma-${KDE_CATV}:6=
	virtual/libudev:=
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXi
	x11-libs/libxkbcommon
	x11-libs/libxkbfile
	x11-misc/xkeyboard-config
"
DEPEND="${COMMON_DEPEND}
	x11-base/xorg-proto
"
# kirigami-addons (pulls in ffmpeg) is only used by the phone variant of the keyboard page
RDEPEND="${COMMON_DEPEND}
	!kde-plasma/plasma-desktop
	>=kde-frameworks/kdeclarative-${KFMIN}:6
	>=kde-frameworks/kirigami-${KFMIN}:6
	>=kde-frameworks/kitemmodels-${KFMIN}:6
	>=kde-frameworks/qqc2-desktop-style-${KFMIN}:6
	kde-plasma/systemsettings:6
"
BDEPEND="
	>=kde-frameworks/kcmutils-${KFMIN}:6
	virtual/pkgconfig
"

src_prepare() {
	cp "${FILESDIR}/CMakeLists-$(ver_cut 1-2).txt" CMakeLists.txt || die
	# only the translations that belong to these pages
	find po -type f ! -name kcm_keyboard.po ! -name kcm_touchpad.po ! -name kcmmouse.po -delete || die
	find po -type d -empty -delete || die
	ecm_src_prepare
}
