#!/bin/sh
#
# BusyBox-based /init for RhetSim's RISC-V Linux boot.
#
# Mounts the pseudo filesystems, keeps the RHETSIM_INIT_* markers used by the
# boot tests, then hands the console over to an interactive shell.

mount -t proc proc /proc
mount -t sysfs sysfs /sys

echo "RHETSIM_INIT_BEGIN"
cat /proc/interrupts

echo "RHETSIM_INIT_SLEEP"
sleep 1
echo "RHETSIM_INIT_SLEPT"
cat /proc/interrupts

echo "RHETSIM_INIT_OK"

# cttyhack makes the console our controlling terminal so the shell gets job
# control and a prompt. exec keeps the shell as PID 1.
exec cttyhack /bin/sh -i
