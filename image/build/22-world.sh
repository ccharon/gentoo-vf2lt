#!/bin/bash
# riscv64 container: build the whole package set; restartable, finished packages come from binpkgs.
# emerge runs with the native Python from /xpy (see 13-xpy.sh), compilers from /xtools.
export BOOTSTRAP=1
if [ ! -d /var/db/repos/gentoo/sys-apps ]; then
  mkdir -p /var/db/repos/gentoo; tar -xf /dl/gentoo-latest.tar.xz -C /var/db/repos/gentoo --strip-components=1; fi
bash /build/20-rv-setup.sh; [ -d /etc/portage/gnupg ] || getuto >/dev/null 2>&1
mkdir -p /logs/pool
[ ! -f /logs/queue.txt ] || /xpy/usr/bin/python3.14 /build/23-pool.py
/xpy/usr/bin/emerge --color n --keep-going --usepkg --binpkg-respect-use=y --backtrack=20 --noreplace "$@" $(cat /build/world)
echo "WORLD-EXIT=$?"
