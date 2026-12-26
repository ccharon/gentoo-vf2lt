#!/bin/bash
# riscv64 container, after 22-world.sh: drop the bootstrap USE flags, then build the board packages
# (kernel, U-Boot, firmware, configuration) as binary packages only; nothing is installed to /boot here.
set -e
unset BOOTSTRAP; bash /build/20-rv-setup.sh
E="/xpy/usr/bin/emerge --color n --usepkg --binpkg-respect-use=y"
$E --oneshot --newuse dev-python/pillow
# build dependencies only: with runtime ones, --onlydeps satisfies virtual/dist-kernel with another kernel
$E --onlydeps --onlydeps-with-rdeps=n --with-bdeps=y --jobs=6 $(cat /build/world-board)
KERNEL=$(grep /gentoo-kernel /build/world-board)
$E -B --nodeps virtual/dist-kernel
( export MAKEOPTS="-j6"; $E -B --jobs=3 $(grep -v /gentoo-kernel /build/world-board) > /logs/board-small.log 2>&1; echo "SMALL-EXIT=$?" >> /logs/board-small.log ) &
rc=0; MAKEOPTS="-j22 -l24" $E -B $KERNEL > /logs/board-kernel.log 2>&1 || rc=$?
echo "KERNEL-EXIT=$rc" >> /logs/board-kernel.log
wait
# four small packages come ready-made from the Gentoo server; the target installs from our directory only
mkdir -p /var/cache/binpkgs; for f in $(cd /var/cache/binhost/gentoo && find . -name "*.gpkg.tar"); do
  [ -e "/var/cache/binpkgs/$f" ] || install -D -m644 "/var/cache/binhost/gentoo/$f" "/var/cache/binpkgs/$f"; done
/xpy/usr/bin/python3.14 /usr/sbin/emaint --fix binhost
echo "BOARD-EXIT=$rc"
