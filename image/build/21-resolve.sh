#!/bin/bash
# Resolve the package set natively (seconds instead of minutes): an amd64 container whose Portage
# configuration and package database come from the riscv64 stage3. Only for "emerge -p"!
# Set up once with "init", then call with emerge options.
set -e
if [ "$1" = init ]; then
  mkdir -p /var/db/repos/gentoo
  tar -xf /dl/gentoo-latest.tar.xz -C /var/db/repos/gentoo --strip-components=1
  rm -rf /etc/portage /var/db/pkg /var/lib/portage/world
  tar -xpf /dl/stage3-*.tar.xz -C / ./etc/portage ./var/db/pkg
  exit
fi
rm -rf /etc/portage/package.*; cp -r /cfg/etc/portage/. /etc/portage/
mkdir -p /var/db/repos/vf2lt; rm -rf /var/db/repos/vf2lt; cp -rT /overlay /var/db/repos/vf2lt
rm -rf /var/db/repos/schiefer-overlay; cp -rT /dl/schiefer-overlay /var/db/repos/schiefer-overlay
ln -sfn /var/db/repos/gentoo/profiles/default/linux/riscv/23.0/rv64/lp64d/desktop/plasma/systemd /etc/portage/make.profile
[ -z "$BOOTSTRAP" ] || cp /build/bootstrap-use /etc/portage/package.use/zz-bootstrap
export FEATURES="-getbinpkg -buildpkg" EMERGE_DEFAULT_OPTS="--with-bdeps=y"
emerge -p --color n "$@" $(cat /build/world) 2>&1 | grep -v profiles/updates
