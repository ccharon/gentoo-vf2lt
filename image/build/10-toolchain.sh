#!/bin/bash
# Runs in the amd64 Gentoo container: builds the riscv64 cross compiler (same GCC version as the stage3)
# and packs it relocatably into /xtools.
set -euo pipefail
mkdir -p /var/db/repos/gentoo
[ -f /var/db/repos/gentoo/profiles/repo_name ] || tar -xf /dl/gentoo-latest.tar.xz -C /var/db/repos/gentoo --strip-components=1
cat >> /etc/portage/make.conf <<M
MAKEOPTS="-j16 -l20"
FEATURES="-sandbox -usersandbox -pid-sandbox -network-sandbox -ipc-sandbox -userpriv buildpkg"
ACCEPT_KEYWORDS="amd64"
M
getuto >/dev/null 2>&1 || true
emerge -q --getbinpkg --jobs 4 sys-devel/crossdev app-eselect/eselect-repository dev-util/patchelf sys-kernel/dracut app-arch/zstd dev-lang/swig dev-python/setuptools sys-apps/dtc dev-embedded/u-boot-tools
mkdir -p /etc/portage/repos.conf /var/db/repos/crossdev/{metadata,profiles}
echo crossdev > /var/db/repos/crossdev/profiles/repo_name
echo 'masters = gentoo' > /var/db/repos/crossdev/metadata/layout.conf
printf '[crossdev]\nlocation = /var/db/repos/crossdev\npriority = 10\nmasters = gentoo\nauto-sync = no\n' > /etc/portage/repos.conf/crossdev.conf
mkdir -p /etc/portage/package.accept_keywords
echo 'cross-riscv64-unknown-linux-gnu/* **' > /etc/portage/package.accept_keywords/zz-vf2lt-cross
# exactly the stage3 versions (identical ABI and headers)
crossdev -t riscv64-unknown-linux-gnu --b '~2.47' --g '~16.2.1_p20261212' --l '~2.43' --portage --quiet-build=y
riscv64-unknown-linux-gnu-gcc -v
