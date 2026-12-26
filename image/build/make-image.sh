#!/bin/bash
# PC, project directory: write out/$1 from the finished container vf2lt-target (see 50-target.sh)
set -eo pipefail
mkdir -p out
docker export vf2lt-target | docker run --rm -i --cap-add SYS_ADMIN --security-opt apparmor=unconfined \
  -v $PWD/target/ids:/ids:ro -v $PWD/overlay/image/build:/build:ro -v $PWD/out:/out \
  vf2lt/boottest bash /build/60-image.sh "$1"
