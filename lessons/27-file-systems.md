---
title: VFAT, XFS by label, swap
section: File systems
learn: GPT partitions with parted, mkfs.vfat, mkfs.xfs -L, mkswap, fstab by UUID and LABEL, swapon
lab: clean
---
# VFAT, XFS by label, swap

On `/dev/vdb` (2 GiB, empty) you make three partitions and put each to
use, for good: a VFAT file system mounted by UUID, an XFS file system
mounted by label, and swap space. The exam says which to use, "by UUID" or
"by label", and both work in fstab. Adding to a disk must not touch what
is already on it, so new partitions go in free space only.

> `parted /dev/vdb mklabel gpt` makes a partition table, `parted
> /dev/vdb mkpart NAME START END` (with START and END in MiB, such as
> `1MiB 501MiB`) a partition, and `parted /dev/vdb print` lists them.
> `fdisk` and `gdisk` do the same interactively. `lsblk -f` and `blkid`
> show each device's file system, label and UUID.

## Three partitions
Make a GPT partition table on `/dev/vdb` and three partitions: about 500 MiB, about 500 MiB, and about 256 MiB. Plan the start and end of each so they follow one another without gaps or overlaps. Check it yourself: `lsblk /dev/vdb` shows vdb1, vdb2 and vdb3 with those sizes.

> Each partition starts where the last one ended:
>
> ```
> parted /dev/vdb mklabel gpt
> parted /dev/vdb mkpart one 1MiB 501MiB
> parted /dev/vdb mkpart two 501MiB 1001MiB
> parted /dev/vdb mkpart three 1001MiB 1257MiB
> ```
>
> `udevadm settle` waits until the new devices appear.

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
Make a VFAT file system on `/dev/vdb1` and mount it at `/mnt/vfat` from fstab, naming it by its UUID, and mount it now. VFAT is what USB sticks and EFI partitions use. Check it yourself: `findmnt /mnt/vfat` shows it, and `mount -a` prints nothing.

> `mkfs.vfat /dev/vdb1`. A VFAT UUID is short, like `ABCD-1234`; `blkid
> /dev/vdb1` shows it. The fstab line:
>
> ```
> UUID=ABCD-1234  /mnt/vfat  vfat  defaults  0 0
> ```
>
> Then `mkdir -p /mnt/vfat`, `systemctl daemon-reload` and `mount -a`,
> which tries every line, so an error shows now rather than at the next
> boot.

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
Make an XFS file system labelled `labdata` on `/dev/vdb2`, and mount it at `/mnt/labdata` from fstab by its label, mounted now. A label is a name you choose, easier to read in fstab than a UUID. Check it yourself: `lsblk -f /dev/vdb2` shows the label, and `findmnt /mnt/labdata` shows it mounted.

> `mkfs.xfs -L labdata /dev/vdb2` sets the label as it makes the file
> system (`xfs_admin -L NAME DEVICE` changes one later; ext4 uses
> `e2label`). The fstab line:
>
> ```
> LABEL=labdata  /mnt/labdata  xfs  defaults  0 0
> ```
>
> Then make the folder, `systemctl daemon-reload` and `mount -a`.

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
Make `/dev/vdb3` swap space, in use now and at every boot, named by UUID in fstab, in addition to any swap server already has. Swap is disk space the kernel can move memory pages to when RAM runs short. Check it yourself: `swapon --show` lists /dev/vdb3 alongside the existing swap.

> `mkswap /dev/vdb3` prepares it and prints its UUID. The fstab line has
> `none` as its mount point and `swap` as its type:
>
> ```
> UUID=...  none  swap  defaults  0 0
> ```
>
> Then `swapon -a` turns on every swap in fstab that is not on yet.
> `swapon --show` and `free -h` show swap in use. Do not touch the
> existing swap line.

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
Reboot server. When it is back, all three should be in use: the VFAT and XFS file systems mounted, and the new swap on. Check it yourself: `findmnt /mnt/vfat /mnt/labdata` and `swapon --show`.

> A typo in any of the three fstab lines would have stopped the boot in
> emergency mode; `lab/console server` would show it.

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
