# BusyBox-based initramfs for the RhetSim RISC-V boot path.
# Built by gen_init_cpio (see build.sh).
dir /dev 0755 0 0
nod /dev/console 0600 0 0 c 5 1
nod /dev/tty 0666 0 0 c 5 0
nod /dev/ttyS0 0600 0 0 c 4 64
nod /dev/null 0666 0 0 c 1 3
dir /proc 0755 0 0
dir /sys 0755 0 0
dir /bin 0755 0 0
dir /etc 0755 0 0
slink /etc/mtab /proc/mounts 0777 0 0

file /init init.sh 0755 0 0
file /bin/busybox busybox 0755 0 0

# Applets used by /init and the interactive shell.
slink /bin/sh busybox 0777 0 0
slink /bin/cat busybox 0777 0 0
slink /bin/mount busybox 0777 0 0
slink /bin/sleep busybox 0777 0 0
slink /bin/cttyhack busybox 0777 0 0
slink /bin/ls busybox 0777 0 0
slink /bin/dmesg busybox 0777 0 0
slink /bin/ps busybox 0777 0 0
slink /bin/free busybox 0777 0 0
slink /bin/uname busybox 0777 0 0
slink /bin/ip busybox 0777 0 0
slink /bin/ifconfig busybox 0777 0 0
slink /bin/mkdir busybox 0777 0 0
slink /bin/rm busybox 0777 0 0
slink /bin/cp busybox 0777 0 0
slink /bin/mv busybox 0777 0 0
slink /bin/grep busybox 0777 0 0
slink /bin/sed busybox 0777 0 0
slink /bin/awk busybox 0777 0 0
slink /bin/head busybox 0777 0 0
slink /bin/tail busybox 0777 0 0
slink /bin/vi busybox 0777 0 0
slink /bin/clear busybox 0777 0 0
slink /bin/stty busybox 0777 0 0
slink /bin/poweroff busybox 0777 0 0
slink /bin/reboot busybox 0777 0 0
