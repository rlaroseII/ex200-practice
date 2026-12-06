#!/bin/sh
# server (lab/up runs it once, as root): names for the lab, the tools the
# exam's machines have, a console that shows GRUB, and nothing the lessons
# would have you do.
set -e
grep -q 'infra.lab.example' /etc/hosts ||
    printf '192.168.150.20 infra.lab.example infra\n192.168.150.10 server.lab.example server\n' >> /etc/hosts
dnf -y -q install man-pages man-db bash-completion tar bzip2 firewalld \
    policycoreutils-python-utils setroubleshoot-server tuned at cronie chrony \
    nfs-utils autofs dosfstools xfsprogs lvm2 httpd flatpak rsync >/dev/null
# as on the exam's machines: SELinux enforcing, firewalld and the usual
# services running
systemctl enable --now firewalld tuned atd crond
# server's time comes from the Internet at first; a lesson points it at infra
# GRUB and the kernel on the serial console too, so lab/console can stop a
# boot (the lesson on getting into a locked system needs that)
d=/etc/default/grub
sed -i '/^GRUB_TERMINAL/d; /^GRUB_SERIAL_COMMAND/d; /^GRUB_TIMEOUT=/d' $d
printf 'GRUB_TIMEOUT=5\nGRUB_TERMINAL="serial console"\nGRUB_SERIAL_COMMAND="serial --speed=115200"\n' >> $d
grubby --update-kernel=ALL --args="console=tty0 console=ttyS0,115200n8"
grub2-mkconfig -o /boot/grub2/grub.cfg >/dev/null 2>&1
# the second network card: no addresses, no connection; its name in a file
for dev in $(nmcli -g DEVICE,TYPE device | awk -F: '$2 == "ethernet" { print $1 }'); do
    ip -4 -o addr show dev "$dev" | grep -q inet && continue
    echo "$dev" > /etc/lab-nic2
    nmcli -g UUID,DEVICE connection show | awk -F: -v d="$dev" '$2 == d { print $1 }' |
        while read -r u; do nmcli connection delete "$u" >/dev/null; done
    printf '[main]\nno-auto-default=interface-name:%s\n' "$dev" > /etc/NetworkManager/conf.d/90-lab-nic2.conf
    nmcli general reload conf >/dev/null 2>&1 || true
    break
done
# as on the exam: no repositories of its own. Every package a lesson needs
# is installed above; a lesson configures infra's repository, and nothing
# then waits on the Internet (dnf would try AlmaLinux's mirrors first).
# dnf config-manager setopt '*.enabled=1' turns them back on.
for f in /etc/yum.repos.d/*.repo; do
    [ -e "$f" ] && sed -i 's/^enabled=1/enabled=0/' "$f"
done
dnf -q clean all >/dev/null 2>&1 || true
