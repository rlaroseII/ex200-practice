---
title: A partition, a file system, a mount
section: Local storage
learn: a GPT label, parted, mkfs.xfs, a mount by UUID in fstab
lab: clean
---
# A partition, a file system, a mount

Storage tasks follow one path: a disk gets a partition table, the table
gets partitions, a partition gets a file system, and the file system is
mounted on a folder, from `/etc/fstab` so that it is mounted again at
every boot. server's spare disks are `/dev/vdb`, `/dev/vdc` and
`/dev/vdd`. Never touch `/dev/vda`: the running system is on it. Run
`lsblk` before every storage command, and read it.

## A GPT label
Give `/dev/vdb` a GPT partition table. A disk needs a partition table before it can hold partitions; GPT is the modern kind (MBR, or "msdos", is the old one, limited to 2 TiB and four primary partitions). Check it yourself: `parted /dev/vdb print` says "Partition Table: gpt".

> Three tools do this. `parted` takes whole commands on its command
> line, which makes it quick and scriptable:
>
> ```
> parted /dev/vdb mklabel gpt
> ```
>
> `gdisk /dev/vdb` (GPT only) and `fdisk /dev/vdb` (`g` for a new GPT
> table, `w` to write) are interactive. Making a new label wipes the old
> table, so check the device name with `lsblk` first.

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
Make one partition on `/dev/vdb`, 512 MiB in size (anything from 500 to 525 MiB counts), so that `/dev/vdb1` exists. Sizes on the exam are given with some slack, because tools round to alignment boundaries. Check it yourself: `lsblk /dev/vdb` shows vdb1 at about 512M.

> `parted /dev/vdb mkpart NAME FSTYPE START END` makes a partition from
> START to END. Start at 1MiB, which aligns the partition well, and end
> 512 MiB later:
>
> ```
> parted /dev/vdb mkpart data xfs 1MiB 513MiB
> ```
>
> The file system type here is only a hint written in the table; it does
> not make a file system. In `fdisk` or `gdisk`: `n`, accept the number
> and first sector, then `+512M` as the last sector, and `w`.
>
> If `/dev/vdb1` is slow to appear, `udevadm settle` waits for it.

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
Make an XFS file system on `/dev/vdb1`. XFS is RHEL's default file system; a partition holds nothing usable until it has one. Check it yourself: `lsblk -f /dev/vdb` shows xfs on vdb1, with a UUID.

> `mkfs.xfs /dev/vdb1` makes it (`mkfs.ext4` would make ext4 instead).
> `-f` forces it over an existing file system, so it is also the way to
> destroy one: be sure of the device name.
>
> XFS can grow but never shrink; ext4 can do both (shrinking only while
> unmounted).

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
Mount the new file system at `/mnt/data`, from an `/etc/fstab` line that names it by its UUID, and mount it now as well. A UUID belongs to the file system itself, so the mount still finds it if the disk's name changes. Check it yourself: `findmnt /mnt/data` shows /dev/vdb1, and `mount -a` prints nothing.

> `blkid /dev/vdb1` shows the file system's UUID. An fstab line has six
> fields: what, where, the type, the options, dump (0) and fsck order (0
> for XFS):
>
> ```
> UUID=1234abcd-...  /mnt/data  xfs  defaults  0 0
> ```
>
> Then make the folder (`mkdir -p /mnt/data`), run `systemctl
> daemon-reload` (systemd builds its mount units from fstab), and `mount
> -a`, which mounts everything listed that is not mounted yet. An error
> from `mount -a` now would be an error at boot later, so fix it before
> you reboot.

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
Reboot server (`systemctl reboot`). When it is back, `/mnt/data` should be mounted by itself, from fstab. This is the test the exam applies to every storage task. Check it yourself, after logging in again: `df -h /mnt/data`.

> If server does not come back, look at its screen: a line in fstab that
> cannot be mounted stops the boot in emergency mode, asking for root's
> password. `lab/console server` on this computer reaches that screen
> (root's password in the lab: redhat). There, `mount -o remount,rw /`,
> fix the line in /etc/fstab, and `systemctl reboot`.
>
> To be safe on the exam, add `nofail` to the options of a line you are
> unsure of: the boot goes on without it.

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
