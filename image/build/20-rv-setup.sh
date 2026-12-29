#!/bin/bash
# riscv64 container: install the Portage configuration (build variant of the target configuration)
set -e
rm -rf /etc/portage/package.*
cp -r /cfg/etc/portage/. /etc/portage/
mkdir -p /etc/kernel; cp -r /cfg/etc/kernel/. /etc/kernel/  # config.d is merged into the kernel config
mkdir -p /var/db/repos/vf2lt && rm -rf /var/db/repos/vf2lt; cp -rT /overlay /var/db/repos/vf2lt
rm -rf /var/db/repos/schiefer-overlay; cp -rT /dl/schiefer-overlay /var/db/repos/schiefer-overlay; chown -R root:root /var/db/repos/schiefer-overlay
eselect profile set default/linux/riscv/23.0/rv64/lp64d/desktop/plasma/systemd
# only for building on the PC (not part of the image)
cat > /etc/portage/make.conf.build <<M
MAKEOPTS="-j12 -l22"
EMERGE_DEFAULT_OPTS="--jobs=8 --load-average=20 --with-bdeps=y"
FEATURES="buildpkg getbinpkg parallel-install -sandbox -usersandbox -pid-sandbox -network-sandbox -ipc-sandbox -userpriv -candy -merge-wait"
PORTAGE_IONICE_COMMAND=""
M
grep -q make.conf.build /etc/portage/make.conf || echo 'source /etc/portage/make.conf.build' >> /etc/portage/make.conf
cat > /etc/portage/bashrc <<'M'
# use the native x86 cross toolchain from /xtools
export PATH="/xtools/bin:${PATH}"
M
mkdir -p /etc/portage/env/www-client; cat > /etc/portage/env/www-client/firefox <<'M'
# Build container only: under qemu-user, starting a missing program ends with status 127 instead of ENOENT.
# NSS passes CC="gcc -std=gnu17" as one word and expects the OSError. Treat both the same.
post_src_prepare() {
	sed -i "s/^    except OSError:\$/    except (OSError, subprocess.CalledProcessError):/" security/nss/coreconf/werror.py || die
}
M
sed -i 's/^MAKEOPTS.*/MAKEOPTS="-j12 -l22"/' /etc/portage/env/lowmem.conf
[ -z "$BOOTSTRAP" ] || cp /build/bootstrap-use /etc/portage/package.use/zz-bootstrap
ln -sfn /var/db/repos/vf2lt/patches /etc/portage/patches
