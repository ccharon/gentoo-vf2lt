#!/bin/bash
# PC: stop the package build in the container completely (verified), then start it again.
# Finished packages are taken from binpkgs. Restarting the container kills every leftover process.
set -e
docker restart -t 5 vf2lt-rv >/dev/null
docker exec vf2lt-rv sh -c 'rm -rf /var/tmp/portage/* /var/tmp/portage/.*lock* /etc/portage/package.*; find /var/cache/binpkgs /var/db/pkg /var/cache/distfiles -name "*portage_lockfile" -delete'
[ "$(docker top vf2lt-rv | grep -c /xpy/usr/bin/emerge)" = 0 ] || { echo "old emerge still running" >&2; exit 1; }
[ ! -f logs/world.log ] || mv logs/world.log "logs/world-$(date +%H%M%S).log"
docker exec -d vf2lt-rv bash -c 'bash /build/22-world.sh > /logs/world.log 2>&1'
