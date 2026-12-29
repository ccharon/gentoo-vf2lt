#!/bin/bash
# Fresh riscv64 container: install the target system from the binary packages and configure it.
# Needs /ids with ROOT_PARTUUID and BOOT_PARTUUID; optional: VF2LT_USER, VF2LT_HOST (host name) and
# VF2LT_BOARD (visionfive-2-lite or visionfive-2-v1.3b).
set -e
. /ids
P=default/linux/riscv/23.0/rv64/lp64d/desktop/plasma/systemd
mkdir -p /var/db/repos/gentoo /var/db/repos/vf2lt /etc/kernel
[ -d /var/db/repos/gentoo/sys-apps ] || tar -xf /dl/gentoo-latest.tar.xz -C /var/db/repos/gentoo --strip-components=1
rm -rf /etc/portage/package.*; cp -r /cfg/etc/. /etc/; rm -rf /var/db/repos/vf2lt; cp -rT /overlay /var/db/repos/vf2lt
rm -rf /var/db/repos/schiefer-overlay; cp -rT /dl/schiefer-overlay /var/db/repos/schiefer-overlay; chown -R root:root /var/db/repos/schiefer-overlay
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

# --- boot
echo "root=PARTUUID=$ROOT_PARTUUID rootfstype=ext4 rootwait rw console=ttyS0,115200 console=tty0 loglevel=4 earlycon=sbi video=efifb:off video=1920x1080@60" > /etc/kernel/cmdline
echo gentoo > /etc/kernel/entry-token
echo "starfive/jh7110-starfive-${VF2LT_BOARD:-visionfive-2-lite}.dtb" > /etc/kernel/devicetree
: > /etc/fstab  # filled at the end: the kernel package refuses to install while a listed /boot is not mounted

export FEATURES="-sandbox -usersandbox -pid-sandbox -network-sandbox -ipc-sandbox -userpriv -buildpkg -getbinpkg"
EM="/xpy/usr/bin/emerge --color n --usepkgonly --binpkg-respect-use=y --with-bdeps=n --jobs=6 --backtrack=20"
$EM --oneshot sys-kernel/installkernel sys-apps/systemd
mkdir -p /boot/EFI/{Linux,BOOT,systemd} /boot/loader
# plasma-desktop contains these pages and blocks the package; a target built before Plasma still has it in its world file
/xpy/usr/bin/emerge --color n --deselect kde-plasma/plasma-input-kcms || true
$EM --noreplace $(cat /build/world) $(grep -v u-boot-vf2lt /build/world-board)
$EM --update --deep --newuse @world

# The UKI and the fallback copy embed the command line: regenerate them in case the kernel was already installed
for k in /lib/modules/*/; do kernel-install add "$(basename "$k")" "$k/vmlinuz"; done
grep -qF "$(cat /etc/kernel/cmdline)" /boot/vf2lt.env
grep -aqF "starfive,${VF2LT_BOARD:-visionfive-2-lite}" /boot/vf2lt/board.dtb
for u in /boot/EFI/Linux/*.efi; do objcopy -O binary --only-section=.dtb "$u" /tmp/uki.dtb; cmp -n "$(stat -c %s /boot/vf2lt/board.dtb)" /tmp/uki.dtb /boot/vf2lt/board.dtb; done

# --- systemd-boot (U-Boot starts the removable-media path, no EFI variables needed)
cp /usr/lib/systemd/boot/efi/systemd-bootriscv64.efi /boot/EFI/BOOT/BOOTRISCV64.EFI
cp /usr/lib/systemd/boot/efi/systemd-bootriscv64.efi /boot/EFI/systemd/
printf 'timeout 3\nconsole-mode keep\neditor yes\n' > /boot/loader/loader.conf

# --- compressed swap in RAM
printf '[zram0]\nzram-size = min(ram / 2, 4096)\ncompression-algorithm = lz4\n' > /etc/systemd/zram-generator.conf

# --- users: initial passwords must be changed at the first login
# The user name comes from target/ids (not part of the repository). The user changes the password at the
# first graphical login (vf2lt-first-login), root at the first console login.
U=${VF2LT_USER:-gentoo}
id "$U" >/dev/null 2>&1 || useradd -m -u 1000 -G wheel,audio,video,render,input,plugdev -s /bin/bash "$U"
printf 'root:gentoo\n%s:gentoo\n' "$U" | chpasswd; chage -d 0 root
install -d -m 750 /etc/sudoers.d; printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/wheel; chmod 440 /etc/sudoers.d/wheel

# --- Plasma preselected in SDDM, US keyboard for users created before the package was installed
install -d -o sddm -g sddm -m 750 /var/lib/sddm
install -o sddm -g sddm -m 600 /usr/share/vf2lt/sddm-state.conf /var/lib/sddm/state.conf
sed -i "s/^User=.*/User=$U/" /var/lib/sddm/state.conf
install -D -m 644 /etc/skel/.config/kxkbrc "/home/$U/.config/kxkbrc"; : > "/home/$U/.config/vf2lt-initial-password"
chown -R "$U:" "/home/$U/.config"

# --- services
systemctl set-default graphical.target
# one by one: with a list, a single unknown unit keeps systemctl from enabling any of them
# sshd stays off until the initial password is changed
for u in sddm NetworkManager bluetooth systemd-timesyncd vf2lt-firstboot serial-getty@ttyS0 upower udisks2 \
         systemd-boot-update; do  # the last one updates systemd-boot in /boot together with systemd
  systemctl -q enable "$u"; systemctl -q is-enabled "$u"
done
systemctl disable systemd-networkd systemd-networkd-wait-online NetworkManager-wait-online 2>/dev/null || true
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service

$EM --noreplace sys-boot/u-boot-vf2lt

cat > /etc/fstab <<F
PARTUUID=$ROOT_PARTUUID  /      ext4  noatime,lazytime          0 1
PARTUUID=$BOOT_PARTUUID  /boot  vfat  noatime,umask=0077        0 2
tmpfs                                          /tmp   tmpfs nosuid,nodev,size=50%     0 0
F

# --- clean up: nothing of the build host may stay in the image
# The copied overlays carry the .git directory of the build host: reflog with a mail address, the list of private
# terms, unreachable objects. Replace them by clones, which hold only what is committed.
# Packages and settings come from the working tree, the overlay in the image from the last commit: they must be the same.
export HOME=/tmp/githome; mkdir -p $HOME; git config --global safe.directory '*'
[ -z "$(git -C /overlay status --porcelain)" ] || { echo "uncommitted changes in the overlay, commit them first" >&2; exit 1; }
for r in "vf2lt /overlay gentoo-vf2lt" "schiefer-overlay /dl/schiefer-overlay schiefer-overlay"; do
  set -- $r; d=/var/db/repos/$1; rm -rf "$d"
  git clone -q --no-local --single-branch --branch main "file://$2" "$d"
  git -C "$d" remote set-url origin "https://github.com/ccharon/$3.git"; rm -rf "$d/.git/logs"
done
export HOME=/root
: > /etc/machine-id; rm -f /var/lib/dbus/machine-id /var/lib/systemd/random-seed /etc/ssh/ssh_host_*
rm -rf /var/tmp/* /tmp/* /var/log/portage/* /root/.bash_history /etc/portage/bashrc /etc/portage/make.conf.build
echo TARGET-OK
