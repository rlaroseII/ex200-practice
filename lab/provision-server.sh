#!/bin/sh
# server (lab/up runs it once, as root): names for the lab, the tools the
# exam's machines have, and nothing the lessons would have you do.
set -e
grep -q 'infra.lab.example' /etc/hosts ||
    printf '192.168.150.20 infra.lab.example infra\n192.168.150.10 server.lab.example server\n' >> /etc/hosts
dnf -y -q install man-pages man-db bash-completion tar bzip2 firewalld \
    policycoreutils-python-utils setroubleshoot-server >/dev/null
# as on the exam's machines: SELinux enforcing, firewalld running
systemctl enable --now firewalld
