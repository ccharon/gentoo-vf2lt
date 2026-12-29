#!/bin/bash
# PC, project directory: rebuild vf2lt-config after a change and refresh the target system (then make-image.sh).
# TARGET names the target as in start-target.sh (default: target).
# Further arguments: packages whose new binaries must be installed again, e.g. sys-kernel/gentoo-kernel
set -eo pipefail
[ -z "$(git -C overlay status --porcelain)" ] || { echo "uncommitted changes in the overlay, commit them first" >&2; exit 1; }
docker exec vf2lt-rv sh -c 'rm -rf /var/db/repos/vf2lt; cp -rT /overlay /var/db/repos/vf2lt; exec /xpy/usr/bin/emerge --color n -B --nodeps --usepkg-exclude=app-admin/vf2lt-config app-admin/vf2lt-config'
docker exec "vf2lt-${TARGET:-target}" sh -c ': > /etc/fstab; export FEATURES="-sandbox -usersandbox -pid-sandbox -network-sandbox -ipc-sandbox -getbinpkg -buildpkg"
  rm -rf /var/db/repos/vf2lt; cp -rT /overlay /var/db/repos/vf2lt; /xpy/usr/bin/emerge --color n --oneshot --nodeps --usepkgonly app-admin/vf2lt-config "$@" && exec bash /build/50-target.sh' sh "$@"
