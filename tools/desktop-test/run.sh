#!/bin/sh
# Regression test for the GPU driver: opens windows in the running KWin session, moves them for 12 s and
# counts crashes in the kernel log (a crashed KWin stays visible as a process while its core is written).
# Run it as the logged-in desktop user, for example over SSH or serial; needs sudo for dmesg.
export XDG_RUNTIME_DIR=/run/user/$(id -u) WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u)/bus QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=LXQt
dir=$(dirname "$(readlink -f "$0")")
sudo -v
cnt() { sudo dmesg | grep -c "unhandled signal"; }
a=$(cnt); Q=$(ls /usr/lib64/qt6/bin/qdbus /usr/bin/qdbus6 /usr/bin/qdbus 2>/dev/null | head -1)
chk() { b=$(cnt); [ "$a" = "$b" ] && echo "ok     $1" || { echo "CRASH  $1"; exit 1; }; }
setsid pcmanfm-qt $HOME >/dev/null 2>&1 & sleep 5; setsid qterminal >/dev/null 2>&1 & sleep 4; setsid pcmanfm-qt /usr/share/icons >/dev/null 2>&1 & sleep 4
chk open
i=$($Q org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$dir/move-windows.js" mv$$); $Q org.kde.KWin /Scripting/Script$i org.kde.kwin.Script.run; sleep 14; chk "move (script $i)"
$Q org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript mv$$ >/dev/null
$Q org.kde.KWin /KWin org.kde.KWin.supportInformation | grep -iE "OpenGL (renderer|version) string|^Compositing Type"
