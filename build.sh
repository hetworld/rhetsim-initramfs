#!/usr/bin/env bash
# Build the freestanding /init and the cpio archive consumed by the kernel.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
KERNEL="${KERNEL_DIR:-${HERE}/../linux-6.1}"
CC="${CROSS_COMPILE:-riscv64-linux-gnu-}gcc"

"$CC" -static -nostdlib -ffreestanding -fno-stack-protector -fno-pic -no-pie \
    -march=rv64ima -mabi=lp64 -O2 \
    -Wl,-e,_start -Wl,--build-id=none \
    -o "$HERE/init" "$HERE/init.c"

# Build the host-side cpio generator directly. Do NOT invoke the kernel
# Makefile without ARCH=riscv: it would reconfigure the tree for the host arch.
HOSTCC="${HOSTCC:-gcc}"
"$HOSTCC" -O2 -o "$HERE/gen_init_cpio" "$KERNEL/usr/gen_init_cpio.c"

(cd "$HERE" && "$HERE/gen_init_cpio" initramfs.spec > initramfs.cpio)

echo "init:  $(file -b "$HERE/init")"
echo "cpio:  $(stat -c '%s bytes' "$HERE/initramfs.cpio")"
