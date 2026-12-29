#!/bin/bash
# PC, project directory: write out/$1 from the finished container vf2lt-${2:-target} (see 50-target.sh)
set -eo pipefail
mkdir -p out
T=${2:-target}; [ -s "$T/ids" ] || { echo "$T/ids is missing" >&2; exit 1; }
docker export "vf2lt-$T" | docker run --rm -i --cap-add SYS_ADMIN --security-opt apparmor=unconfined \
  -v $PWD/$T/ids:/ids:ro -v $PWD/overlay/image/build:/build:ro -v $PWD/out:/out \
  vf2lt/boottest bash /build/60-image.sh "$1"
