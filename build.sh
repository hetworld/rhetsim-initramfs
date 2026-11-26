#!/usr/bin/env bash
# Build the BusyBox-based initramfs cpio consumed by the kernel.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
KERNEL="${KERNEL_DIR:-${HERE}/../linux-6.1}"

if [ ! -x "$HERE/busybox" ]; then
    echo "missing $HERE/busybox; run build-busybox.sh first" >&2
    exit 1
fi

# Build the host-side cpio generator directly. Do NOT invoke the kernel
# Makefile without ARCH=riscv: it would reconfigure the tree for the host arch.
HOSTCC="${HOSTCC:-gcc}"
"$HOSTCC" -O2 -o "$HERE/gen_init_cpio" "$KERNEL/usr/gen_init_cpio.c"

(cd "$HERE" && "$HERE/gen_init_cpio" initramfs.spec > initramfs.cpio)

echo "busybox: $(file -b "$HERE/busybox")"
echo "cpio:    $(stat -c '%s bytes' "$HERE/initramfs.cpio")"
