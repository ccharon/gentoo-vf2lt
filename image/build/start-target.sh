#!/bin/bash
# Start the emulated riscv64 container that becomes the target system (run on the PC, project
# directory = current directory). $1 is the name of the target (default: target): its directory holds the file ids with
# ROOT_PARTUUID and BOOT_PARTUUID of the image, the container is named vf2lt-$1.
set -e
T=${1:-target}; [ -s "$T/ids" ] || { echo "$T/ids is missing" >&2; exit 1; }
[ -z "$(git -C overlay status --porcelain)" ] || { echo "uncommitted changes in the overlay, commit them first" >&2; exit 1; }
docker run -d --name vf2lt-$T --platform linux/riscv64 --memory 32g --hostname vf2lt \
  -v $PWD/cache/qemu-riscv64:/usr/bin/qemu-riscv64:ro -v $PWD/dl:/dl:ro -v $PWD/$T/ids:/ids:ro \
  -v $PWD/overlay/image/build:/build:ro -v $PWD/overlay/image/rootfs:/cfg:ro -v $PWD/overlay:/overlay:ro \
  -v $PWD/cache/binpkgs:/var/cache/binpkgs:ro vf2lt/stage3:20261221 /bin/sleep infinity
docker cp -q cache/xpy vf2lt-$T:/xpy 2>/dev/null || docker cp cache/xpy vf2lt-$T:/xpy >/dev/null
