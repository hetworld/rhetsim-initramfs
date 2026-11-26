#!/usr/bin/env bash
# Build the static rv64ima BusyBox embedded in the initramfs.
#
# The simulated CPU is rv64ima with no F/D extensions, so BusyBox must use the
# lp64 (soft-float) ABI. MUSL_SYSROOT must point at a riscv64 soft-float musl
# install (musl configured with CROSS_COMPILE=riscv64-linux-gnu- and
# CFLAGS='-march=rv64ima -mabi=lp64') whose musl-gcc spec links musl's
# crt1/crti/crtn and a soft-float libgcc (the distro libgcc has no SF/DF
# helpers; see the soft-fp build used during bring-up).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
BUSYBOX_SRC="${BUSYBOX_SRC:-${HERE}/../softfloat/busybox/busybox-1.36.1}"
MUSL_SYSROOT="${MUSL_SYSROOT:-${HERE}/../softfloat/sysroot}"
CROSS_COMPILE="${CROSS_COMPILE:-riscv64-linux-gnu-}"
CC="${CC:-${MUSL_SYSROOT}/bin/musl-gcc -march=rv64ima -mabi=lp64}"

make -C "$BUSYBOX_SRC" ARCH=riscv CROSS_COMPILE="$CROSS_COMPILE" defconfig
sed -i 's/^# CONFIG_STATIC is not set/CONFIG_STATIC=y/' "$BUSYBOX_SRC/.config"
yes "" | make -C "$BUSYBOX_SRC" ARCH=riscv CROSS_COMPILE="$CROSS_COMPILE" oldconfig
make -C "$BUSYBOX_SRC" -j"$(nproc)" ARCH=riscv CROSS_COMPILE="$CROSS_COMPILE" \
    CC="$CC" HOSTCC="${HOSTCC:-gcc}"

cp "$BUSYBOX_SRC/busybox" "$HERE/busybox"
echo "busybox: $(file -b "$HERE/busybox")"
