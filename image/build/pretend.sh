#!/bin/bash
bash /build/20-rv-setup.sh >/dev/null 2>&1
emerge -pv --color n --autounmask=y --autounmask-use=y --autounmask-license=y --backtrack=3 "$@" $(cat /build/world) 2>&1 | grep -v profiles/updates
