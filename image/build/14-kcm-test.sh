#!/bin/bash
# amd64 container with KWin and System Settings: build plasma-input-kcms with Portage, install it and
# (skipped with the argument "pages") open every page in a headless KWin session with LXQt as desktop. Fails on build or QML errors.
set -e
mkdir -p /etc/portage/repos.conf /var/db/repos/vf2lt /etc/portage/package.accept_keywords
rm -rf /var/db/repos/vf2lt; cp -rT /overlay /var/db/repos/vf2lt
printf '[vf2lt]\nlocation = /var/db/repos/vf2lt\nauto-sync = no\n' > /etc/portage/repos.conf/vf2lt.conf
echo 'kde-plasma/plasma-input-kcms **' > /etc/portage/package.accept_keywords/vf2lt
[ "$1" = pages ] || FEATURES="-sandbox -usersandbox -network-sandbox -pid-sandbox -ipc-sandbox" \
  emerge --color n -q1 --getbinpkg --usepkg --usepkg-exclude=kde-plasma/plasma-input-kcms \
  kde-plasma/plasma-input-kcms > /kcm-build.log 2>&1 || { tail -40 /kcm-build.log; exit 1; }
# containers lack CAP_SYS_NICE, and the kernel then refuses to run a file that carries it
setcap -r "$(command -v kwin_wayland)" 2>/dev/null || true
id t >/dev/null 2>&1 || useradd -m t
cat > /tmp/pages.sh <<'S'
#!/bin/sh
systemsettings --list | grep -E 'kcm_(mouse|touchpad|keyboard|kscreen)'
for p in kcm_mouse kcm_touchpad kcm_keyboard; do
  timeout 8 systemsettings $p > /tmp/$p.log 2>&1; echo "$p rc=$? (124 = still open, fine)"
done
S
chmod 755 /tmp/pages.sh; rm -f /tmp/kcm_*.log
install -d -m 700 -o t /tmp/rt
runuser -u t -- env HOME=/home/t XDG_RUNTIME_DIR=/tmp/rt XDG_CURRENT_DESKTOP=LXQt LANG=de_DE.UTF-8 \
  timeout 50 dbus-run-session kwin_wayland --virtual --no-lockscreen --exit-with-session /tmp/pages.sh \
  2>/tmp/kwin.log || true
for p in kcm_mouse kcm_touchpad kcm_keyboard; do
  [ -f /tmp/$p.log ] || { echo "$p: not started"; exit 1; }
  echo "== $p"; sort /tmp/$p.log | uniq -c | cut -c1-220 | head -12
done
! grep -hE 'is not installed|is not a type|Error loading|Could not find|ReferenceError|TypeError' /tmp/kcm_*.log
