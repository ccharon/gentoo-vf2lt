#!/bin/bash
# Fresh riscv64 container: install the target system from the binary packages and configure it.
# Needs /etc/vf2lt-ids with ROOT_PARTUUID and BOOT_PARTUUID.
set -e
. /ids
P=default/linux/riscv/23.0/rv64/lp64d/desktop/plasma/systemd
mkdir -p /var/db/repos/gentoo /var/db/repos/vf2lt /etc/kernel
[ -d /var/db/repos/gentoo/sys-apps ] || tar -xf /dl/gentoo-latest.tar.xz -C /var/db/repos/gentoo --strip-components=1
rm -rf /etc/portage/package.*; cp -r /cfg/etc/. /etc/; cp -rT /overlay /var/db/repos/vf2lt
ln -sfn /var/db/repos/vf2lt/patches /etc/portage/patches
eselect profile set $P

# --- locale, time, keyboard: German system, US keyboard
printf 'de_DE.UTF-8 UTF-8\nen_US.UTF-8 UTF-8\n' > /etc/locale.gen; locale-gen -q
echo 'LANG=de_DE.UTF-8' > /etc/locale.conf
printf 'KEYMAP=us\nXKBLAYOUT=us\nXKBMODEL=pc105\n' > /etc/vconsole.conf
ln -sfn ../usr/share/zoneinfo/Europe/Berlin /etc/localtime
mkdir -p /etc/X11/xorg.conf.d /etc/xdg
printf 'Section "InputClass"\n  Identifier "keyboard"\n  MatchIsKeyboard "on"\n  Option "XkbLayout" "us"\n  Option "XkbModel" "pc105"\nEndSection\n' > /etc/X11/xorg.conf.d/00-keyboard.conf
printf '[Layout]\nLayoutList=us\nUse=true\n' > /etc/xdg/kxkbrc
printf '[Formats]\nLANG=de_DE.UTF-8\n\n[Translations]\nLANGUAGE=de\n' > /etc/xdg/plasma-localerc
echo vf2lt > /etc/hostname
printf '127.0.0.1 localhost vf2lt\n::1 localhost vf2lt\n' > /etc/hosts

# --- boot
echo "root=PARTUUID=$ROOT_PARTUUID rootfstype=ext4 rootwait rw console=ttyS0,115200 console=tty0 earlycon=sbi" > /etc/kernel/cmdline
echo gentoo > /etc/kernel/entry-token
cat > /etc/fstab <<F
PARTUUID=$ROOT_PARTUUID  /      ext4  noatime,lazytime          0 1
PARTUUID=$BOOT_PARTUUID  /boot  vfat  noatime,umask=0077        0 2
tmpfs                                          /tmp   tmpfs nosuid,nodev,size=50%     0 0
F

export FEATURES="-sandbox -usersandbox -pid-sandbox -network-sandbox -ipc-sandbox -userpriv -buildpkg -getbinpkg"
EM="/xpy/usr/bin/emerge --color n --usepkgonly --binpkg-respect-use=y --with-bdeps=n --jobs=6 --backtrack=20"
$EM --oneshot sys-kernel/installkernel sys-apps/systemd
mkdir -p /boot/EFI/{Linux,BOOT,systemd} /boot/loader
$EM --noreplace $(cat /build/world) $(grep -v u-boot-vf2lt /build/world-board)
$EM --update --deep --newuse @world

# --- systemd-boot (U-Boot starts the removable-media path, no EFI variables needed)
cp /usr/lib/systemd/boot/efi/systemd-bootriscv64.efi /boot/EFI/BOOT/BOOTRISCV64.EFI
cp /usr/lib/systemd/boot/efi/systemd-bootriscv64.efi /boot/EFI/systemd/
printf 'timeout 3\nconsole-mode keep\neditor yes\n' > /boot/loader/loader.conf

# --- compressed swap in RAM
printf '[zram0]\nzram-size = min(ram / 2, 4096)\ncompression-algorithm = zstd\n' > /etc/systemd/zram-generator.conf

# --- users: initial passwords must be changed at the first login
useradd -m -G wheel,audio,video,render,input,plugdev -s /bin/bash gentoo 2>/dev/null || useradd -m -G wheel,audio,video,input -s /bin/bash gentoo
printf 'root:gentoo\ngentoo:gentoo\n' | chpasswd; chage -d 0 root; chage -d 0 gentoo
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/wheel; chmod 440 /etc/sudoers.d/wheel

# --- LXQt preselected in SDDM, US keyboard for users created before the package was installed
install -d -o sddm -g sddm -m 750 /var/lib/sddm
install -o sddm -g sddm -m 600 /usr/share/vf2lt/sddm-state.conf /var/lib/sddm/state.conf
install -D -m 644 /etc/skel/.config/kxkbrc /home/gentoo/.config/kxkbrc; chown -R gentoo: /home/gentoo/.config

# --- services
systemctl set-default graphical.target
systemctl enable sddm NetworkManager sshd bluetooth systemd-timesyncd vf2lt-firstboot serial-getty@ttyS0 power-profiles-daemon 2>&1 | grep -v Created || true
systemctl disable systemd-networkd systemd-networkd-wait-online NetworkManager-wait-online 2>/dev/null || true
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service

$EM --noreplace sys-boot/u-boot-vf2lt

# --- clean up: nothing of the build host may stay in the image
: > /etc/machine-id; rm -f /var/lib/dbus/machine-id /var/lib/systemd/random-seed /etc/ssh/ssh_host_*
rm -rf /var/tmp/* /tmp/* /var/log/portage/* /root/.bash_history /etc/portage/bashrc /etc/portage/make.conf.build
echo TARGET-OK
