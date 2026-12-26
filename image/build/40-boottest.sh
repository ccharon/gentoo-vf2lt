#!/bin/bash
# Test the boot chain in QEMU: U-Boot ($1 = vendor|mainline) -> vf2_uEnv/boot.scr -> systemd-boot -> UKI -> Kernel -> Root (NVMe)
# The test device tree claims 4 GB while the machine has 8 GB, like the real board: 8 GB must arrive.
# $2 = efi|direct ; $3 = auto: type nothing, U-Boot must find the system by itself (mainline only) ; /k/t = built kernel tree
set -e
W=$(mktemp -d); cd $W; B=/opt/sdb/usr/lib/systemd/boot/efi; F=/overlay/sys-boot/vf2lt-boot/files
qemu-system-riscv64 -M virt,dumpdtb=board.dtb -smp 4 -m 4G -device nvme,serial=x >/dev/null 2>&1
mkdir -p r/{dev,proc,sys,sbin}; cat > init.c <<'C'
#include <stdio.h>
#include <sys/mount.h>
#include <sys/reboot.h>
#include <unistd.h>
int main(){char b[600]={0};mount("p","/proc","proc",0,0);FILE*f=fopen("/proc/cmdline","r");fgets(b,599,f);printf("INIT-REACHED cmdline=%s\n",b);f=fopen("/proc/meminfo","r");fgets(b,599,f);printf("INIT-MEM %s\n",b);fflush(stdout);sleep(1);reboot(RB_POWER_OFF);}
C
riscv64-linux-gnu-gcc -static -o r/sbin/init init.c
truncate -s 900M d.img
sgdisk -a 2048 -n 1:4096:+2M -n 2:8192:+4M -n 3:16384:+512M -t 3:EF00 -A 3:set:2 -n 4:0:0 d.img >/dev/null
U=$(sgdisk -i 4 d.img | sed -n 's/^Partition unique GUID: //p' | tr A-F a-f)
CMD="root=PARTUUID=$U rootwait console=ttyS0,115200 earlycon=sbi vf2lt.path"
/usr/bin/ukify build --linux=/k/t/arch/riscv/boot/Image --devicetree=board.dtb --cmdline="$CMD=uki" --uname=7.3.11-test --os-release='ID=gentoo
PRETTY_NAME=Gentoo-Test' --efi-arch=riscv64 --stub=$B/linuxriscv64.efi.stub --output=k.efi >/dev/null
mkimage -A riscv -O linux -T script -C none -d $F/boot.cmd boot.scr >/dev/null
printf 'vf2lt_mode=%s\nvf2lt_args=%s\n' "$2" "$CMD=direct" > vf2lt.env; printf 'timeout 1\n' > loader.conf
truncate -s 512M p3; mkfs.vfat -F32 p3 >/dev/null; export MTOOLS_SKIP_CHECK=1
mmd -i p3 ::EFI ::EFI/BOOT ::EFI/Linux ::EFI/systemd ::loader ::vf2lt
mcopy -i p3 $F/vf2_uEnv.txt boot.scr vf2lt.env ::; mcopy -i p3 loader.conf ::loader/
mcopy -i p3 $B/systemd-bootriscv64.efi ::EFI/BOOT/BOOTRISCV64.EFI; mcopy -i p3 k.efi ::EFI/Linux/gentoo-7.3.11.efi
mcopy -i p3 /k/t/arch/riscv/boot/Image board.dtb ::vf2lt/
dd if=p3 of=d.img bs=512 seek=16384 conv=notrunc status=none
S4=$(sgdisk -i 4 d.img | sed -n 's/^First sector: \([0-9]*\).*/\1/p'); L=$(sgdisk -i 4 d.img | sed -n 's/^Partition size: \([0-9]*\).*/\1/p')
truncate -s $((L*512)) p4; mkfs.ext4 -q -d r p4; dd if=p4 of=d.img bs=512 seek=$S4 conv=notrunc status=none
cat > t.exp <<X
set timeout 100
spawn qemu-system-riscv64 -M virt -smp 4 -m 8G -nographic -kernel /ub/qemu-$1.bin -drive if=none,id=n,file=d.img,format=raw -device nvme,drive=n,serial=x -no-reboot
if {"$3" ne "auto"} {
expect "autoboot"; send " "
expect "=> "; send "nvme scan\r"
expect "=> "; send "setenv bootdev nvme; setenv devnum 0; setenv memory_addr 80000000; setenv memory_size 200000000; load nvme 0:3 \\\${loadaddr} /vf2_uEnv.txt || load nvme 0:3 0x88000000 /vf2_uEnv.txt; env import -t \\\${fileaddr} \\\${filesize}; run boot2\r"
}
expect { "INIT-REACHED" { expect "INIT-MEM*\n"; puts "\nTEST-OK" } "Kernel panic" { puts "\nTEST-PANIC" } timeout { puts "\nTEST-TIMEOUT" } eof { puts "\nTEST-EOF" } }
X
expect t.exp > /logs/boot-$1-$2${3:+-$3}.log 2>&1 || true
