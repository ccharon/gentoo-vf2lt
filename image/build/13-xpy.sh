#!/bin/bash
# Runs in an amd64 Gentoo container: pack Python + Portage relocatably into /xpy so that emerge itself
# (dependency resolution, merging) runs natively inside the emulated riscv64 container.
set -e
command -v patchelf >/dev/null || emerge -q --oneshot dev-util/patchelf >/dev/null 2>&1
X=/xpy; V=python3.14; rm -rf $X; mkdir -p $X/{lib,usr/bin,usr/lib}
cp -L /usr/bin/$V $X/usr/bin/; cp -a /usr/lib/$V $X/usr/lib/; rm -rf $X/usr/lib/$V/test
cp -L /lib64/ld-linux-x86-64.so.2 $X/lib/
mapfile -t so < <(find $X/usr -name '*.so'; echo $X/usr/bin/$V)
for r in 1 2 3; do for e in "${so[@]}" $X/lib/*.so*; do ldd "$e" 2>/dev/null | awk '$3 ~ /^\//{print $3}'; done | sort -u | while read -r l; do [ -e "$X/lib/${l##*/}" ] || cp -L "$l" $X/lib/; done; done
patchelf --set-interpreter $X/lib/ld-linux-x86-64.so.2 $X/usr/bin/$V
for e in "${so[@]}" $X/lib/*.so*; do case $e in */ld-linux*|*/lib/libc.so*) ;; *) patchelf --force-rpath --set-rpath $X/lib "$e";; esac; done
cp /usr/lib/python-exec/$V/{emerge,ebuild} $X/usr/bin/
sed -i "1s,.*,#!$X/usr/bin/$V," $X/usr/bin/{emerge,ebuild}
emerge --version | head -1; du -sh $X
