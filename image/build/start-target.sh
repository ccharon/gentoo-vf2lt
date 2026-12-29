#!/bin/bash
# Start the emulated riscv64 container that becomes the target system (run on the PC, project
# directory = current directory). target/ids holds ROOT_PARTUUID and BOOT_PARTUUID of the image.
set -e
[ -z "$(git -C overlay status --porcelain)" ] || { echo "uncommitted changes in the overlay, commit them first" >&2; exit 1; }
docker run -d --name vf2lt-target --platform linux/riscv64 --memory 32g --hostname vf2lt \
  -v $PWD/cache/qemu-riscv64:/usr/bin/qemu-riscv64:ro -v $PWD/dl:/dl:ro -v $PWD/target/ids:/ids:ro \
  -v $PWD/overlay/image/build:/build:ro -v $PWD/overlay/image/rootfs:/cfg:ro -v $PWD/overlay:/overlay:ro \
  -v $PWD/cache/binpkgs:/var/cache/binpkgs:ro vf2lt/stage3:20261221 /bin/sleep infinity
docker cp -q cache/xpy vf2lt-target:/xpy 2>/dev/null || docker cp cache/xpy vf2lt-target:/xpy >/dev/null
