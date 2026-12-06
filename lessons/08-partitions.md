---
title: A partition, a file system, a mount
section: Local storage
learn: a GPT label, parted, mkfs.xfs, a mount by UUID in fstab
lab: clean
---
# A partition, a file system, a mount

Server's spare disks are `/dev/vdb`, `/dev/vdc` and `/dev/vdd`. Never
touch `/dev/vda`: the system is on it. `lsblk` first, always.

## A GPT label
Give `/dev/vdb` a GPT partition table.

> `parted /dev/vdb mklabel gpt` (or `gdisk`, or `fdisk` with `g`).

```hint
`parted DEVICE mklabel ...`, or `gdisk`/`fdisk` interactively. `parted DEVICE print` shows the label.
```

```check
# why: /dev/vdb has no GPT partition table
[ "$(blkid -o value -s PTTYPE /dev/vdb)" = gpt ]
```

```solution
parted -s /dev/vdb mklabel gpt
```

## A 512 MiB partition
Make one partition on `/dev/vdb`, 512 MiB (500 to 525 MiB counts), so `/dev/vdb1`.

> `parted /dev/vdb mkpart data xfs 1MiB 513MiB`; `udevadm settle` if the
> device is slow to show. `lsblk` shows sizes.

```hint
parted's `mkpart` takes a start and an end; starting at 1MiB keeps it aligned. `lsblk` shows the new partition.
```

```check
# why: /dev/vdb1 is missing or not between 500 and 525 MiB
[ -b /dev/vdb1 ] && s=$(lsblk -bdno SIZE /dev/vdb1) && [ "$s" -ge 524288000 ] && [ "$s" -le 550502400 ]
```

```solution
parted -s /dev/vdb mkpart data xfs 1MiB 513MiB
udevadm settle
```

## An XFS file system
Make an XFS file system on `/dev/vdb1`.

```hint
Each file system has its own `mkfs.TYPE`.
```

```check
# why: /dev/vdb1 does not hold an XFS file system
[ "$(blkid -o value -s TYPE /dev/vdb1)" = xfs ]
```

```solution
mkfs.xfs -f /dev/vdb1
```

## Mounted for good, by UUID
Mount it at `/mnt/data`, from an `/etc/fstab` line that names it by UUID, and mount it now.

> `blkid /dev/vdb1` shows the UUID. After editing fstab:
> `systemctl daemon-reload`, then `mount -a` (an error there is an error
> at boot).

```hint
`blkid` shows a partition's UUID. An fstab line is: what, where, type, options, dump, pass. `mount -a` (after `systemctl daemon-reload`) tests the file.
```

```check
# why: /dev/vdb1 is not mounted at /mnt/data, or fstab does not name it by UUID
u=$(blkid -o value -s UUID /dev/vdb1) && [ -n "$u" ] &&
grep -Eq "^[[:space:]]*UUID=\"?$u\"?[[:space:]]+/mnt/data/?[[:space:]]+xfs[[:space:]]" /etc/fstab &&
findmnt -rno SOURCE /mnt/data | grep -qx /dev/vdb1
```

```solution
mkdir -p /mnt/data
echo "UUID=$(blkid -o value -s UUID /dev/vdb1) /mnt/data xfs defaults 0 0" >> /etc/fstab
systemctl daemon-reload
mount /mnt/data
```

## Still there after a reboot
Reboot server (`systemctl reboot`). When it is back, `/mnt/data` should be mounted by itself.

> If server does not come back, the console shows why: an fstab line
> that cannot mount stops the boot in emergency mode. `lab/console
> server` on this computer reaches it (root's password: redhat).

```hint
Only fstab brings mounts back after a reboot. Test with `mount -a` before you reboot.
```

```check rebooted
# why: server has not rebooted yet, or /mnt/data did not come back mounted
findmnt -rno SOURCE /mnt/data | grep -qx /dev/vdb1
```

```solution
systemctl reboot
```
