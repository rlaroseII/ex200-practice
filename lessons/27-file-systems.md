---
title: VFAT, XFS by label, swap
section: File systems
learn: GPT partitions with parted, mkfs.vfat, mkfs.xfs -L, mkswap, fstab by UUID and LABEL, swapon
lab: clean
---
# VFAT, XFS by label, swap

On `/dev/vdb` (2 GiB, empty) make three partitions and put each to use,
for good: the exam says "by UUID" or "by label", and both work in fstab.

> `parted /dev/vdb mklabel gpt`, then `parted /dev/vdb mkpart NAME
> START END` (in MiB: `1MiB 501MiB`), `parted /dev/vdb print`. Or
> `fdisk`/`gdisk` interactively. `lsblk -f` and `blkid` show file
> systems, labels and UUIDs. Add to a disk without touching what is on it:
> new partitions in free space only.

## Three partitions
Make a GPT partition table on `/dev/vdb` and three partitions: about 500 MiB, about 500 MiB, and about 256 MiB.

```hint
parted's `mklabel`, then `mkpart` three times with starts and ends in MiB (from 1MiB). `lsblk /dev/vdb` shows them.
```

```check
# why: /dev/vdb is not GPT with three partitions of about 500, 500 and 256 MiB
[ "$(lsblk -dno PTTYPE /dev/vdb)" = gpt ] &&
s=$(lsblk -bno SIZE /dev/vdb1 /dev/vdb2 /dev/vdb3 2>/dev/null | tr '\n' ' ') &&
set -- $s && [ $# = 3 ] &&
[ "$1" -ge 450000000 ] && [ "$1" -le 600000000 ] && [ "$2" -ge 450000000 ] && [ "$2" -le 600000000 ] &&
[ "$3" -ge 230000000 ] && [ "$3" -le 300000000 ]
```

```solution
parted -s /dev/vdb mklabel gpt mkpart data1 1MiB 501MiB mkpart data2 501MiB 1001MiB mkpart swap1 1001MiB 1257MiB
udevadm settle
```

## VFAT, by UUID
Make a VFAT file system on `/dev/vdb1` and mount it at `/mnt/vfat` from fstab by its UUID, mounted now.

> `mkfs.vfat /dev/vdb1`; a VFAT UUID is short (`ABCD-1234`). fstab:
> `UUID=ABCD-1234 /mnt/vfat vfat defaults 0 0`. `mount -a` (after
> `systemctl daemon-reload`) tries the whole file, so an error shows now
> and not at the next boot.

```hint
`mkfs.vfat`. A VFAT UUID is short (ABCD-1234); `blkid` shows it. The fstab type is vfat.
```

```check
# why: /dev/vdb1 is not VFAT, not mounted at /mnt/vfat, or not in fstab by UUID
u=$(blkid -s UUID -o value /dev/vdb1) && [ -n "$u" ] && [ "$(blkid -s TYPE -o value /dev/vdb1)" = vfat ] &&
grep -Eq "^[[:space:]]*UUID=\"?$u\"?[[:space:]]+/mnt/vfat/?[[:space:]]+vfat[[:space:]]" /etc/fstab &&
findmnt -rno SOURCE /mnt/vfat | grep -qx /dev/vdb1
```

```solution
mkfs.vfat /dev/vdb1 >/dev/null
mkdir -p /mnt/vfat
echo "UUID=$(blkid -s UUID -o value /dev/vdb1) /mnt/vfat vfat defaults 0 0" >> /etc/fstab
systemctl daemon-reload
mount /mnt/vfat
```

## XFS, by label
Make an XFS file system labelled `labdata` on `/dev/vdb2` and mount it at `/mnt/labdata` from fstab by its label, mounted now.

> `mkfs.xfs -L labdata /dev/vdb2` (`xfs_admin -L` relabels one). fstab:
> `LABEL=labdata /mnt/labdata xfs defaults 0 0`. ext4 labels: `e2label`.

```hint
mkfs.xfs takes a label as an option; fstab can name a file system by LABEL= as well as UUID=.
```

```check
# why: /dev/vdb2 is not XFS labelled labdata, not mounted at /mnt/labdata, or not in fstab by LABEL
[ "$(blkid -s LABEL -o value /dev/vdb2)" = labdata ] && [ "$(blkid -s TYPE -o value /dev/vdb2)" = xfs ] &&
grep -Eq '^[[:space:]]*LABEL="?labdata"?[[:space:]]+/mnt/labdata/?[[:space:]]+xfs[[:space:]]' /etc/fstab &&
findmnt -rno SOURCE /mnt/labdata | grep -qx /dev/vdb2
```

```solution
mkfs.xfs -q -f -L labdata /dev/vdb2
mkdir -p /mnt/labdata
echo 'LABEL=labdata /mnt/labdata xfs defaults 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/labdata
```

## Swap, added
Make `/dev/vdb3` swap space, on now and at every boot, by UUID, in addition to any swap server already has.

> `mkswap /dev/vdb3`, fstab: `UUID=... none swap defaults 0 0`, `swapon
> -a`. `swapon --show` and `free -h` show it.

```hint
Swap is made with its own mk command and turned on with another; in fstab its mount point is none and its type swap.
```

```check
# why: /dev/vdb3 is not swap, not on, or not in fstab by UUID
u=$(blkid -s UUID -o value /dev/vdb3) && [ -n "$u" ] && [ "$(blkid -s TYPE -o value /dev/vdb3)" = swap ] &&
grep -Eq "^[[:space:]]*UUID=\"?$u\"?[[:space:]]+(none|swap)[[:space:]]+swap[[:space:]]" /etc/fstab &&
swapon --show=NAME --noheadings | grep -qx /dev/vdb3
```

```solution
mkswap /dev/vdb3 >/dev/null
echo "UUID=$(blkid -s UUID -o value /dev/vdb3) none swap defaults 0 0" >> /etc/fstab
swapon -a
```

## After a reboot
Reboot server. When it is back, all three are in use.

```hint
`mount -a` and `swapon -a` test fstab before the reboot does.
```

```check rebooted
# why: server has not rebooted yet, or a mount or the swap did not come back
findmnt -rno SOURCE /mnt/vfat | grep -qx /dev/vdb1 && findmnt -rno SOURCE /mnt/labdata | grep -qx /dev/vdb2 &&
swapon --show=NAME --noheadings | grep -qx /dev/vdb3
```

```solution
systemctl reboot
```
