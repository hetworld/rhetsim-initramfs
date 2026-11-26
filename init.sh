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

# The kernel hands PID 1 /dev/console fds, which cannot serve as a ctty.
# Reopen the real serial device, then become a session leader and attach it
# as the controlling terminal (setsid -c) so ash can enable job control.
exec </dev/ttyS0 >/dev/ttyS0 2>&1
exec setsid -c /bin/sh -i
