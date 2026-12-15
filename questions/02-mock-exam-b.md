---
exam: Mock exam B
count: 18
minutes: 180
pass: 70
lab: clean
host: server
reboot: server
---
A second full practice exam, other tasks: 18 on server, 3 hours. server is
rebooted before grading. Its root password is unknown at the start:
getting in through its console (`lab/console server`, in a terminal on
this computer) is the first task, as on the exam. `s` opens a shell on
server as student.

The disks: `/dev/vdb` and `/dev/vdc` (2 GiB each) are empty. infra
(`infra.lab.example`) has NFS exports and a package repository.

```setup
echo "root:$(head -c 24 /dev/urandom | base64)" | chpasswd
mkdir -p /srv/web
echo 'it works' > /srv/web/index.html
chcon -R -t var_t /srv/web 2>/dev/null || true
semanage fcontext -d '/srv/web(/.*)?' >/dev/null 2>&1 || true
setsebool -P httpd_enable_homedirs off
systemctl disable --now atd >/dev/null 2>&1
mkdir -p /srv/data/big /srv/data/small
head -c 3M /dev/zero > /srv/data/big/archive.img
head -c 5M /dev/zero > /srv/data/big/video.raw
head -c 10k /dev/zero > /srv/data/small/note.txt
```

## root's password is `Recovered-2026` (set it from the console: interrupt the boot).

```check
# why: root's password is not Recovered-2026
h=$(getent shadow root | cut -d: -f2)
python3 -W ignore -c 'import crypt, sys; sys.exit(crypt.crypt("Recovered-2026", sys.argv[1]) != sys.argv[1])' "$h"
```

```solution
echo 'root:Recovered-2026' | chpasswd
```

## The second network card (its name is in /etc/lab-nic2): a connection `lab2` with `10.150.3.10/24` and `fd00:150:3::10/64`, both by hand, up at boot; the name `storage.lab.example` resolves to `10.150.3.20`.

```check
# why: lab2 does not have both addresses by hand and start at boot, or storage.lab.example does not resolve
d=$(cat /etc/lab-nic2)
ip -4 -o addr show dev "$d" | grep -q ' 10\.150\.3\.10/24 ' && ip -6 -o addr show dev "$d" | grep -q ' fd00:150:3::10/64 ' &&
[ "$(nmcli -g connection.interface-name connection show lab2 2>/dev/null)" = "$d" ] &&
[ "$(getent hosts storage.lab.example | awk '{ print $1 }')" = 10.150.3.20 ]
```

```solution
nmcli connection add con-name lab2 type ethernet ifname "$(cat /etc/lab-nic2)" ipv4.method manual ipv4.addresses 10.150.3.10/24 \
    ipv6.method manual ipv6.addresses fd00:150:3::10/64 >/dev/null
nmcli connection up lab2 >/dev/null
echo '10.150.3.20 storage.lab.example storage' >> /etc/hosts
```

## Flathub (`https://dl.flathub.org/repo/flathub.flatpakrepo`) is a system-wide Flatpak remote named `flathub`.

```check
# why: flathub is not a system-wide Flatpak remote
flatpak remotes --system --columns=name 2>/dev/null | grep -qx flathub
```

```solution
flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

## A VFAT file system on a 300 MiB partition of `/dev/vdb`, mounted at `/mnt/share` by UUID at boot.

```check
# why: no 300 MiB VFAT partition of /dev/vdb is mounted at /mnt/share by UUID from fstab
src=$(findmnt -rno SOURCE /mnt/share) && [ "$(blkid -s TYPE -o value "$src")" = vfat ] &&
case "$src" in /dev/vdb[0-9]*) ;; *) exit 1 ;; esac &&
u=$(blkid -s UUID -o value "$src") && grep -Eq "^[[:space:]]*UUID=\"?$u\"?[[:space:]]+/mnt/share/?[[:space:]]" /etc/fstab &&
s=$(lsblk -bno SIZE "$src") && [ "$s" -ge 280000000 ] && [ "$s" -le 340000000 ]
```

```solution
parted -s /dev/vdb mklabel gpt mkpart share 1MiB 301MiB
udevadm settle
mkfs.vfat /dev/vdb1 >/dev/null
mkdir -p /mnt/share
echo "UUID=$(blkid -s UUID -o value /dev/vdb1) /mnt/share vfat defaults 0 0" >> /etc/fstab
systemctl daemon-reload
mount /mnt/share
```

## On `/dev/vdc`: the volume group `vgdb`, and in it the logical volume `lvdb` of 500 MiB, ext4 labelled `dbdata`, mounted at `/mnt/db` by label at boot.

```check
# why: vgdb/lvdb (500 MiB, ext4 labelled dbdata) is not mounted at /mnt/db by label from fstab
[ "$(lvs --noheadings --units m -o lv_size vgdb/lvdb 2>/dev/null | tr -d ' ')" = 500.00m ] &&
[ "$(blkid -s LABEL -o value /dev/vgdb/lvdb)" = dbdata ] && [ "$(blkid -s TYPE -o value /dev/vgdb/lvdb)" = ext4 ] &&
grep -Eq '^[[:space:]]*LABEL="?dbdata"?[[:space:]]+/mnt/db/?[[:space:]]+ext4[[:space:]]' /etc/fstab &&
findmnt -rno SOURCE /mnt/db | grep -qx /dev/mapper/vgdb-lvdb
```

```solution
pvcreate -q /dev/vdc >/dev/null
vgcreate -q vgdb /dev/vdc >/dev/null
lvcreate -q -y -L 500M -n lvdb vgdb >/dev/null
mkfs.ext4 -q -L dbdata /dev/vgdb/lvdb
mkdir -p /mnt/db
echo 'LABEL=dbdata /mnt/db ext4 defaults 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/db
```

## `infra.lab.example:/exports/shared` is mounted at `/mnt/shared` at boot.

```check
# why: infra's /exports/shared is not mounted at /mnt/shared from fstab
findmnt -rno FSTYPE,SOURCE /mnt/shared | grep -Eq '^nfs4? infra(\.lab\.example)?:/exports/shared$' &&
grep -Eq '^[[:space:]]*infra(\.lab\.example)?:/exports/shared/?[[:space:]]+/mnt/shared/?[[:space:]]' /etc/fstab
```

```solution
mkdir -p /mnt/shared
echo 'infra.lab.example:/exports/shared /mnt/shared nfs defaults,_netdev 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/shared
```

## A systemd timer `report.timer` runs `report.service` every Monday at 06:00; the service runs `/usr/bin/logger weekly report`. The timer is enabled.

```check
# why: report.timer does not run report.service on Mondays at 06:00, or is not enabled
[ "$(systemctl is-enabled report.timer 2>/dev/null)" = enabled ] && systemctl is-active -q report.timer &&
systemctl show -p TimersCalendar report.timer | grep -q 'OnCalendar=Mon \*-\*-\* 06:00:00' &&
systemctl cat report.service 2>/dev/null | grep -Eq '^ExecStart=/usr/bin/logger "?weekly report"?$'
```

```solution
printf '[Service]\nType=oneshot\nExecStart=/usr/bin/logger weekly report\n' > /etc/systemd/system/report.service
printf '[Timer]\nOnCalendar=Mon *-*-* 06:00:00\n\n[Install]\nWantedBy=timers.target\n' > /etc/systemd/system/report.timer
systemctl daemon-reload
systemctl enable --now report.timer
```

## The user `alex` has the UID 2001, the group `dba` (GID 3000) as a secondary group, the password `Practice-2026`, and a password that must be changed every 30 days, with a warning 7 days before.

```check
# why: alex does not have UID 2001, dba (GID 3000), the password, or the 30-day maximum
[ "$(id -u alex 2>/dev/null)" = 2001 ] && [ "$(getent group dba | cut -d: -f3)" = 3000 ] && id -nG alex | grep -qw dba &&
[ "$(getent shadow alex | cut -d: -f5,6)" = 30:7 ] &&
h=$(getent shadow alex | cut -d: -f2) &&
python3 -W ignore -c 'import crypt, sys; sys.exit(crypt.crypt("Practice-2026", sys.argv[1]) != sys.argv[1])' "$h"
```

```solution
groupadd -g 3000 dba
useradd -u 2001 -G dba alex
echo 'alex:Practice-2026' | chpasswd
chage -M 30 -W 7 alex
```

## `/root/hosts.hard` is a hard link to `/etc/hosts`, and `/root/hosts.soft` a symbolic link to it.

```check
# why: /root/hosts.hard is not a hard link to /etc/hosts, or /root/hosts.soft not a symbolic link to it
[ "$(stat -c %i /root/hosts.hard 2>/dev/null)" = "$(stat -c %i /etc/hosts)" ] && [ ! -L /root/hosts.hard ] &&
[ -L /root/hosts.soft ] && [ "$(readlink -f /root/hosts.soft)" = /etc/hosts ]
```

```solution
ln /etc/hosts /root/hosts.hard
ln -s /etc/hosts /root/hosts.soft
```

## `/srv/web` and everything in it have the SELinux type `httpd_sys_content_t`, and keep it if contexts are restored.

```check
# why: /srv/web is not httpd_sys_content_t by a semanage fcontext rule
[ "$(stat -c %C /srv/web/index.html | cut -d: -f3)" = httpd_sys_content_t ] &&
[ "$(matchpathcon -n /srv/web/index.html 2>/dev/null | cut -d: -f3)" = httpd_sys_content_t ]
```

```solution
semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?'
restorecon -R /srv/web
```

## The SELinux boolean `httpd_enable_homedirs` is on, now and after reboots.

```check
# why: httpd_enable_homedirs is not on persistently
getsebool httpd_enable_homedirs | grep -q -- '--> on$' &&
semanage boolean -l -C 2>/dev/null | grep -Eq '^httpd_enable_homedirs[[:space:]]+\(on[[:space:]]*,[[:space:]]*on\)'
```

```solution
setsebool -P httpd_enable_homedirs on
```

## The firewall allows TCP port 8080 and the `https` service, now and after reboots.

```check
# why: 8080/tcp and https are not allowed both now and permanently
firewall-cmd -q --query-port=8080/tcp && firewall-cmd -q --query-service=https &&
firewall-cmd -q --permanent --query-port=8080/tcp && firewall-cmd -q --permanent --query-service=https
```

```solution
firewall-cmd -q --permanent --add-port=8080/tcp --add-service=https
firewall-cmd -q --reload
```

## sshd on server refuses logins as root.

```check
# why: sshd still permits root logins (sshd -T)
sshd -T 2>/dev/null | grep -qx 'permitrootlogin no'
```

```solution
printf 'PermitRootLogin no\n' > /etc/ssh/sshd_config.d/00-no-root.conf
systemctl reload sshd
```

## `atd` runs, and starts at boot.

```check
# why: atd is not running, or not enabled
systemctl is-active -q atd && [ "$(systemctl is-enabled atd)" = enabled ]
```

```solution
systemctl enable --now atd
```

## `/root/big-files` lists the full paths of the files under `/srv/data` larger than 1 MiB, one per line.

```check
# why: /root/big-files does not list exactly the files over 1 MiB under /srv/data
[ "$(sort /root/big-files 2>/dev/null)" = "$(printf '/srv/data/big/archive.img\n/srv/data/big/video.raw')" ]
```

```solution
find /srv/data -type f -size +1M > /root/big-files
```

## Every kernel entry starts with the argument `quiet` removed and `audit=1` added.

```check
# why: the kernel entries do not all have audit=1 and no quiet, or the running kernel was not booted with them
grubby --info=ALL 2>/dev/null | grep '^args=' > /tmp/.args.$$
ok=1
grep -qw quiet /tmp/.args.$$ && ok=0
grep -v 'audit=1' /tmp/.args.$$ | grep -q . && ok=0
[ -s /tmp/.args.$$ ] || ok=0
rm -f /tmp/.args.$$
[ $ok = 1 ] && grep -qw 'audit=1' /proc/cmdline
```

```solution
grubby --update-kernel=ALL --remove-args=quiet --args=audit=1
```

## New files that `student` creates are not readable by others (umask `027` in student's login shell).

```check
# why: student's login shell does not set umask 027
[ "$(su - student -c umask 2>/dev/null)" = 0027 ]
```

```solution
echo 'umask 027' >> /home/student/.bashrc
```

## `/usr/local/bin/older-than DAYS DIR` prints the files under DIR not changed for more than DAYS days, one per line; with fewer than two arguments it prints `usage: older-than DAYS DIR` to stderr and exits 2.

```check
# why: older-than does not list the right files, or does not print its usage line and fail with fewer than two arguments
f=/usr/local/bin/older-than
t=$(mktemp -d) && touch -d '10 days ago' "$t/old" && touch "$t/new" &&
out=$($f 5 "$t" 2>/dev/null)
find "$t" -mindepth 1 -delete; rmdir "$t"
[ -x $f ] && [ "$out" = "$t/old" ] && [ "$($f 2>&1 >/dev/null)" = 'usage: older-than DAYS DIR' ] && { $f 5 >/dev/null 2>&1; [ $? = 2 ]; }
```

```solution
cat > /usr/local/bin/older-than <<'X'
#!/bin/bash
if [ $# -lt 2 ]; then
    echo "usage: older-than DAYS DIR" >&2
    exit 2
fi
find "$2" -type f -mtime +"$1"
X
chmod 755 /usr/local/bin/older-than
```
