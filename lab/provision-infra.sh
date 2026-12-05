#!/bin/sh
# infra (lab/up runs it once, as root): NFS exports for the autofs and NFS
# lessons, a time source for server, and a package repository (the exam has
# no Internet: its packages come from a repository like this one).
set -e
grep -q 'server.lab.example' /etc/hosts ||
    printf '192.168.150.10 server.lab.example server\n192.168.150.20 infra.lab.example infra\n' >> /etc/hosts
dnf -y -q install nfs-utils chrony httpd createrepo_c >/dev/null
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
# passwords over ssh, for the lessons that copy files with scp (the lab is
# reachable only from this computer)
printf 'PasswordAuthentication yes\n' > /etc/ssh/sshd_config.d/00-lab-passwords.conf
systemctl restart sshd
systemctl enable --now nfs-server
exportfs -ra
grep -q '^allow 192.168.150.0/24' /etc/chrony.conf ||
    printf 'allow 192.168.150.0/24\nlocal stratum 8\n' >> /etc/chrony.conf
systemctl enable --now chronyd
systemctl restart chronyd
# http://infra.lab.example/repo: a repository (zsh);
# http://infra.lab.example/rpms: a package file (tree) to install from disk
mkdir -p /var/www/html/repo /var/www/html/rpms
dnf -q download --destdir /var/www/html/repo zsh >/dev/null
dnf -q download --destdir /var/www/html/rpms tree >/dev/null
createrepo_c -q /var/www/html/repo
restorecon -R /var/www/html
systemctl enable --now httpd
if systemctl is-active -q firewalld; then
    for s in nfs mountd rpc-bind ntp http; do firewall-cmd -q --permanent --add-service=$s; done
    firewall-cmd -q --reload
fi
