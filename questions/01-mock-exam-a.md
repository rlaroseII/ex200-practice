---
exam: Mock exam A
count: 20
minutes: 180
pass: 70
lab: clean
host: server
reboot: server
---
A full practice exam: 20 tasks on server, 3 hours, in the exam's manner.
Everything you do must still hold after a reboot: server is rebooted
before grading, as Red Hat does. `s` opens a shell on server (`sudo -i`
there). The pass mark (70%) is this course's; Red Hat does not publish how
tasks are weighed.

The disks: `/dev/vdb` (2 GiB), `/dev/vdc` (2 GiB) are empty; `/dev/vdd`
holds the volume group `vg_old`. infra (`infra.lab.example`) has a package
repository at `http://infra.lab.example/repo`, NFS exports, and NTP.

```setup
id jacques >/dev/null 2>&1 || useradd jacques
mkdir -p /opt/projects /var/tmp/drafts
for f in /opt/projects/plan.txt /var/tmp/drafts/notes.txt /home/jacques/todo.txt; do
    echo "jacques wrote $f" > "$f"
    chown jacques "$f"
done
id ops >/dev/null 2>&1 || useradd ops
systemctl set-default graphical.target >/dev/null 2>&1
rm -rf /var/log/journal
mkdir -p /etc/systemd/journald.conf.d
printf '[Journal]\nStorage=auto\n' > /etc/systemd/journald.conf.d/00-lab.conf
systemctl restart systemd-journald
tuned-adm profile powersave >/dev/null 2>&1 || true
pvcreate -q /dev/vdd >/dev/null
vgcreate -q vg_old /dev/vdd >/dev/null
lvcreate -q -y -L 200M -n lv_old vg_old >/dev/null
mkfs.ext4 -q /dev/vg_old/lv_old
mkdir -p /mnt/old
echo '/dev/vg_old/lv_old /mnt/old ext4 defaults 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/old
echo 'keep me' > /mnt/old/keep.txt
```

## The second network card (its name is in /etc/lab-nic2): a connection `lab2` with `10.150.2.10/24` set by hand, up now and at boot.

```check
# why: the connection lab2 is not up with 10.150.2.10/24 by hand, or does not start at boot
d=$(cat /etc/lab-nic2)
[ "$(nmcli -g connection.interface-name,ipv4.method connection show lab2 2>/dev/null | tr '\n' ' ')" = "$d manual " ] &&
ip -4 -o addr show dev "$d" | grep -q ' 10\.150\.2\.10/24 '
```

```solution
nmcli connection add con-name lab2 type ethernet ifname "$(cat /etc/lab-nic2)" ipv4.method manual ipv4.addresses 10.150.2.10/24 ipv6.method disabled >/dev/null
nmcli connection up lab2 >/dev/null
```

## server's hostname is `node1.lab.example`.

```check
# why: the static hostname is not node1.lab.example
[ "$(hostname)" = node1.lab.example ] && [ "$(cat /etc/hostname)" = node1.lab.example ]
```

```solution
hostnamectl hostname node1.lab.example
```

## dnf uses the repository `http://infra.lab.example/repo` (id `labrepo`, no signature check), and `zsh` is installed.

```check
# why: dnf has no repository labrepo at http://infra.lab.example/repo without gpgcheck, or zsh is not installed
dnf -q repolist --enabled 2>/dev/null | grep -q '^labrepo[[:space:]]' &&
dnf -q --disablerepo='*' --enablerepo=labrepo repoquery zsh 2>/dev/null | grep -q '^zsh' && rpm -q zsh >/dev/null
```

```solution
printf '[labrepo]\nname=Lab repository\nbaseurl=http://infra.lab.example/repo\nenabled=1\ngpgcheck=0\n' > /etc/yum.repos.d/labrepo.repo
dnf -y -q install zsh
```

## A group `sysadms`; users `natasha` and `harry` with `sysadms` as a secondary group; a user `sarah` with no interactive shell, not in `sysadms`. All three have the password `Practice-2026`.

```check
# why: the group sysadms and users natasha, harry (in it) and sarah (nologin, not in it) are not all there with their password
pw() { h=$(getent shadow "$1" | cut -d: -f2); python3 -W ignore -c 'import crypt, sys; sys.exit(crypt.crypt("Practice-2026", sys.argv[1]) != sys.argv[1])' "$h"; }
getent group sysadms >/dev/null &&
id -nG natasha | grep -qw sysadms && [ "$(id -gn natasha)" != sysadms ] &&
id -nG harry | grep -qw sysadms && [ "$(id -gn harry)" != sysadms ] &&
! id -nG sarah | grep -qw sysadms && case "$(getent passwd sarah | cut -d: -f7)" in /sbin/nologin|/usr/sbin/nologin|/bin/false|/usr/bin/false) ;; *) false ;; esac &&
pw natasha && pw harry && pw sarah
```

```solution
groupadd sysadms
useradd -G sysadms natasha
useradd -G sysadms harry
useradd -s /sbin/nologin sarah
for u in natasha harry sarah; do echo "$u:Practice-2026" | chpasswd; done
```

## `/common/admin`: owned by the group `sysadms`, whose members can read, write and enter it, others nothing; new files in it belong to `sysadms`.

```check
# why: /common/admin is not group sysadms, mode 2770 (setgid, nothing for others)
getent group sysadms >/dev/null && [ "$(stat -c '%G %a' /common/admin 2>/dev/null)" = 'sysadms 2770' ]
```

```solution
getent group sysadms >/dev/null || groupadd sysadms
mkdir -p /common/admin
chgrp sysadms /common/admin
chmod 2770 /common/admin
```

## The user `natasha` runs `logger EX200 in progress` every day at 14:23 (create natasha if she does not exist yet).

```check
# why: natasha has no cron job running logger EX200 in progress at 14:23 every day
crontab -l -u natasha 2>/dev/null | grep -Eq '^[[:space:]]*23[[:space:]]+14[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+(/usr/bin/)?logger[[:space:]]+"?EX200 in progress"?[[:space:]]*$'
```

```solution
id natasha >/dev/null 2>&1 || useradd natasha
echo '23 14 * * * logger EX200 in progress' | crontab -u natasha -
```

## server takes its time from `infra.lab.example` only.

```check
# why: chronyd does not use infra.lab.example as its only source
[ "$(grep -Ec '^[[:space:]]*(server|pool)[[:space:]]' /etc/chrony.conf)" = 1 ] &&
grep -Eq '^[[:space:]]*server[[:space:]]+infra(\.lab\.example)?[[:space:]]' /etc/chrony.conf &&
systemctl is-enabled -q chronyd && systemctl is-active -q chronyd
```

```solution
sed -i 's/^\([[:space:]]*\)\(server\|pool\)[[:space:]]/#&/' /etc/chrony.conf
echo 'server infra.lab.example iburst' >> /etc/chrony.conf
systemctl enable chronyd
systemctl restart chronyd
```

## With autofs, `/remote/USER` mounts `infra.lab.example:/exports/home/USER` for any user there (try remoteuser1), read-write.

```check
# why: /remote/remoteuser1 does not mount infra's home read-write through autofs
systemctl is-enabled -q autofs && grep -q "remoteuser1's home" /remote/remoteuser1/WELCOME 2>/dev/null &&
findmnt -rno OPTIONS /remote/remoteuser1 | grep -q '\brw\b'
```

```solution
echo '/remote /etc/auto.remote' > /etc/auto.master.d/remote.autofs
echo '* -rw,sync infra.lab.example:/exports/home/&' > /etc/auto.remote
systemctl enable --now autofs
systemctl restart autofs
```

## Find every file owned by the user `jacques` and copy them into `/root/found` (the folder holds the copies, nothing else).

```check
# why: /root/found does not hold copies of exactly jacques's files
# (every file he owns, by name, and nothing else: useradd made his mail spool too)
[ -d /root/found ] &&
[ "$(find /root/found -type f -printf '%f\n' | sort)" = "$(find / -xdev -user jacques -type f -printf '%f\n' 2>/dev/null | sort -u)" ] &&
for f in plan.txt notes.txt todo.txt; do grep -q "jacques wrote" "/root/found/$f" 2>/dev/null || exit 1; done
```

```solution
mkdir -p /root/found
find / -xdev -user jacques -type f -exec cp {} /root/found/ \; 2>/dev/null
```

## `/root/ssh-lines` holds the lines of `/etc/services` that contain `ssh`, in their order there.

```check
# why: /root/ssh-lines is not the lines of /etc/services containing ssh, in order
[ -f /root/ssh-lines ] && [ "$(cat /root/ssh-lines)" = "$(grep ssh /etc/services)" ]
```

```solution
grep ssh /etc/services > /root/ssh-lines
```

## `/root/local.tar.bz2`: a bzip2-compressed tar archive of `/usr/local`.

```check
# why: /root/local.tar.bz2 is not a bzip2 tar of /usr/local
tar -tjf /root/local.tar.bz2 2>/dev/null | grep -Eq '^/?usr/local/bin/?$'
```

```solution
tar -cjf /root/local.tar.bz2 /usr/local 2>/dev/null
```

## On `/dev/vdc`: the volume group `vgroup` with 16 MiB extents, and in it the logical volume `lvdata` of 40 extents, XFS, mounted at `/mnt/data` at boot.

```check
# why: vgroup (16 MiB extents) with lvdata (40 extents, XFS) is not mounted at /mnt/data from fstab
[ "$(vgs --noheadings --units m -o vg_extent_size vgroup 2>/dev/null | tr -d ' ')" = 16.00m ] &&
[ "$(lvs --noheadings -o lv_size --units m vgroup/lvdata 2>/dev/null | tr -d ' ')" = 640.00m ] &&
findmnt -rno SOURCE,FSTYPE /mnt/data | grep -qx '/dev/mapper/vgroup-lvdata xfs'
```

```solution
pvcreate -q /dev/vdc >/dev/null
vgcreate -q -s 16M vgroup /dev/vdc >/dev/null
lvcreate -q -y -l 40 -n lvdata vgroup >/dev/null
mkfs.xfs -q /dev/vgroup/lvdata
mkdir -p /mnt/data
echo '/dev/vgroup/lvdata /mnt/data xfs defaults 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/data
```

## 256 MiB more swap, from a partition on `/dev/vdb`, on at boot, beside what server already has.

```check
# why: there is no extra 256 MiB swap partition on /dev/vdb in use and in fstab
for d in $(swapon --show=NAME --noheadings); do
    case "$d" in /dev/vdb[0-9]*) s=$(lsblk -bno SIZE "$d"); [ "$s" -ge 230000000 ] && [ "$s" -le 300000000 ] && exit 0 ;; esac
done
exit 1
```

```solution
parted -s /dev/vdb mklabel gpt mkpart swap1 1MiB 257MiB
udevadm settle
mkswap /dev/vdb1 >/dev/null
echo "UUID=$(blkid -s UUID -o value /dev/vdb1) none swap defaults 0 0" >> /etc/fstab
swapon -a
```

## Grow `vg_old/lv_old` (mounted at `/mnt/old`) to 400 MiB (380 to 420 is fine), its file system with it, keeping its files.

```check
# why: lv_old and its file system are not about 400 MiB, or its files are gone
s=$(lvs --noheadings --units m --nosuffix -o lv_size vg_old/lv_old 2>/dev/null | tr -d ' ' | cut -d. -f1)
f=$(df -m --output=size /mnt/old 2>/dev/null | tail -n 1 | tr -d ' ')
[ -n "$s" ] && [ "$s" -ge 380 ] && [ "$s" -le 420 ] && [ "$f" -ge 330 ] && grep -qx 'keep me' /mnt/old/keep.txt
```

```solution
lvextend -q -r -L 400M vg_old/lv_old >/dev/null
```

## server uses the tuned profile tuned recommends for it.

```check
# why: the active tuned profile is not the recommended one
r=$(tuned-adm recommend 2>/dev/null)
[ -n "$r" ] && tuned-adm active 2>/dev/null | grep -q ": $r\$"
```

```solution
tuned-adm profile "$(tuned-adm recommend)"
```

## The user `ops` can run any command as root with sudo, without a password.

```check
# why: ops can not run commands as root through sudo without a password
sudo -l -U ops 2>/dev/null | grep -Eq '\(ALL( : ALL)?\) NOPASSWD: ALL$'
```

```solution
echo 'ops ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/ops
chmod 440 /etc/sudoers.d/ops
```

## Passwords of users created from now on expire after 90 days.

```check
# why: PASS_MAX_DAYS in /etc/login.defs is not 90
grep -Eq '^[[:space:]]*PASS_MAX_DAYS[[:space:]]+90[[:space:]]*$' /etc/login.defs
```

```solution
sed -i 's/^[[:space:]]*PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/' /etc/login.defs
```

## The journal is kept across reboots.

```check
# why: the journal is not persistent (/var/log/journal or Storage=persistent)
[ -d /var/log/journal ] && [ "$(journalctl --list-boots 2>/dev/null | grep -cE '[0-9a-f]{32}')" -ge 2 ]
```

```solution
mkdir -p /var/log/journal
systemctl restart systemd-journald
journalctl --flush
```

## server boots into the multi-user target.

```check
# why: the default target is not multi-user.target
[ "$(systemctl get-default)" = multi-user.target ]
```

```solution
systemctl set-default multi-user.target
```

## `/usr/local/bin/backup-etc DIR` writes a gzip-compressed tar archive of `/etc` to `DIR/etc-YYYYMMDD.tar.gz` (today's date); with no argument it prints `usage: backup-etc DIR` and exits 1.

```check
# why: backup-etc does not write DIR/etc-YYYYMMDD.tar.gz, or does not print its usage line and fail without an argument
f=/usr/local/bin/backup-etc
t=$(mktemp -d) &&
$f "$t" >/dev/null 2>&1
ok=0
tar -tzf "$t/etc-$(date +%Y%m%d).tar.gz" 2>/dev/null | grep -Eq '^/?etc/hosts$' && ok=1
find "$t" -mindepth 1 -delete; rmdir "$t"
[ $ok = 1 ] && [ -x $f ] && { $f >/dev/null 2>&1; [ $? = 1 ]; } && $f 2>&1 | grep -q '^usage: backup-etc DIR$'
```

```solution
cat > /usr/local/bin/backup-etc <<'X'
#!/bin/bash
if [ -z "$1" ]; then
    echo "usage: backup-etc DIR"
    exit 1
fi
tar -czf "$1/etc-$(date +%Y%m%d).tar.gz" /etc 2>/dev/null
X
chmod 755 /usr/local/bin/backup-etc
```
