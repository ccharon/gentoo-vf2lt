#!/bin/bash
# Start the emulated riscv64 build container (run on the PC, project directory = current directory)
docker run -d --name vf2lt-rv --platform linux/riscv64 --memory 46g \
  -v $PWD/cache/qemu-riscv64:/usr/bin/qemu-riscv64:ro -v $PWD/cache/xtools:/xtools:ro -v $PWD/dl:/dl:ro \
  -v $PWD/overlay/image/build:/build:ro -v $PWD/overlay/image/rootfs:/cfg:ro -v $PWD/overlay:/overlay:ro \
  -v $PWD/logs:/logs -v $PWD/cache/distfiles:/var/cache/distfiles -v $PWD/cache/binpkgs:/var/cache/binpkgs \
  vf2lt/stage3:20261221 /bin/sleep infinity
