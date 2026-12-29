#!/bin/bash
# amd64 container (as root, needs CAP_SYS_ADMIN for a bind mount): turn the target tree /target into a bootable GPT image /out/$1
# The tree comes as a tar stream on stdin (docker export), see make-image.sh.
set -e
. /ids; I=/out/$1; T=/target; rm -f "$I"; mkdir -p $T
tar -xpf - -C $T --xattrs --xattrs-include='*' --numeric-owner --exclude=dev/* \
  --exclude=xpy --exclude=ids --exclude=build --exclude=cfg --exclude=dl --exclude=overlay \
  --exclude=.dockerenv --exclude=usr/bin/qemu-riscv64 --exclude='pre.sh' --exclude='p2.sh' --exclude='plan.log'
# Docker mounts its own versions of these three files over the real ones
H=${VF2LT_HOST:-vf2lt}; echo "$H" > $T/etc/hostname
printf '127.0.0.1 localhost %s\n::1 localhost %s\n' "$H" "$H" > $T/etc/hosts
rm -f $T/etc/resolv.conf; : > $T/etc/resolv.conf
rm -rf $T/run/* $T/var/tmp/* $T/tmp/*; mkdir -p $T/{dev,proc,sys,run,tmp,boot,var/tmp}; chmod 1777 $T/tmp $T/var/tmp
for f in etc/hostname etc/fstab boot/boot.scr boot/vf2_uEnv.txt boot/EFI/BOOT/BOOTRISCV64.EFI boot/vf2lt/Image \
         boot/vf2lt/board.dtb usr/share/vf2lt/u-boot/u-boot.itb; do [ -s "$T/$f" ] || { echo "missing: $f" >&2; exit 1; }; done
ls $T/boot/EFI/Linux/*.efi
LEAK=$(find $T/var/db/repos -path '*/.git/*' \( -name private-terms -o -path '*/.git/logs' \)); [ -z "$LEAK" ] || { echo "data of the build host: $LEAK" >&2; exit 1; }
getcap $T/usr/bin/kwin_wayland 2>/dev/null || true
BOOT=$((512*1024*1024))
# size in 4 KiB blocks as ext4 stores it; "du" would report the compressed size of the build host
read -r USED FILES < <(find $T -xdev -path $T/boot -prune -o -printf '%s %y\n' |
  awk '{n++; if ($2=="f") b+=int(($1+4095)/4096); else if ($2=="d") b++} END{printf "%.0f %d\n", b*4096, n}')
RSZ=$(( (USED*112/100 + 1024*1024*1024) / 1048576 * 1048576 ))
echo "files: $FILES, data: $((USED/1048576)) MiB, root file system: $((RSZ/1048576)) MiB"
truncate -s $((16384*512 + BOOT + RSZ + 2*1048576)) "$I"
sgdisk -a 2048 -n 1:4096:+2M -t 1:2E54B353-1271-4842-806F-E436D6AF6985 -c 1:spl \
  -n 2:8192:+4M -t 2:5B193300-FC78-40CD-8002-E86C45580B47 -c 2:uboot \
  -n 3:16384:+512M -t 3:EF00 -A 3:set:2 -c 3:boot -u 3:$BOOT_PARTUUID \
  -n 4:0:+$((RSZ/1048576))M -t 4:8300 -c 4:root -u 4:$ROOT_PARTUUID "$I" >/dev/null
export MTOOLS_SKIP_CHECK=1; F=/out/.p3; R=/out/.p4; rm -f $F $R
truncate -s $BOOT $F; mkfs.vfat -F32 -n BOOT $F >/dev/null; mcopy -s -i $F $T/boot/* ::
# /boot is its own partition: hide its content from the root file system while that is written
truncate -s $RSZ $R; mkdir /empty; mount --bind /empty $T/boot
mkfs.ext4 -q -i 8192 -L gentoo -d $T $R; umount $T/boot; e2fsck -fn $R >/dev/null
U=$T/usr/share/vf2lt/u-boot
dd if=$U/u-boot-spl.bin.normal.out of="$I" bs=512 seek=4096 conv=notrunc status=none
dd if=$U/u-boot.itb of="$I" bs=512 seek=8192 conv=notrunc status=none
S4=$(sgdisk -i 4 "$I" | sed -n 's/^First sector: \([0-9]*\).*/\1/p')
dd if=$F of="$I" bs=1M seek=$((16384*512)) oflag=seek_bytes conv=notrunc status=none
dd if=$R of="$I" bs=1M seek=$((S4*512)) oflag=seek_bytes conv=notrunc,sparse status=none
rm -f $F $R; sgdisk -v "$I" | tail -2; ls -lh "$I"; echo IMAGE-OK
