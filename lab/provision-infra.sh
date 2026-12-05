#!/bin/sh
# infra (lab/up runs it once, as root): NFS exports for the autofs and NFS
# lessons, and a time source for server.
set -e
grep -q 'server.lab.example' /etc/hosts ||
    printf '192.168.150.10 server.lab.example server\n192.168.150.20 infra.lab.example infra\n' >> /etc/hosts
dnf -y -q install nfs-utils chrony >/dev/null
mkdir -p /exports/shared /exports/home/remoteuser1 /exports/home/remoteuser2
echo "shared from infra" > /exports/shared/README
for u in 1 2; do
    echo "remoteuser$u's home, from infra" > /exports/home/remoteuser$u/WELCOME
    chown -R 160$u:160$u /exports/home/remoteuser$u     # (remoteuser1 is 1601 on server)
done
cat > /etc/exports <<'X'
/exports/shared 192.168.150.0/24(rw,sync)
/exports/home   192.168.150.0/24(rw,sync)
X
systemctl enable --now nfs-server
exportfs -ra
grep -q '^allow 192.168.150.0/24' /etc/chrony.conf ||
    printf 'allow 192.168.150.0/24\nlocal stratum 8\n' >> /etc/chrony.conf
systemctl enable --now chronyd
systemctl restart chronyd
if systemctl is-active -q firewalld; then
    for s in nfs mountd rpc-bind ntp; do firewall-cmd -q --permanent --add-service=$s; done
    firewall-cmd -q --reload
fi
