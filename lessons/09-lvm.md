---
title: Logical volumes
section: Local storage
learn: pvcreate, vgcreate with an extent size, lvcreate by extents, ext4, fstab
lab: clean
---
# Logical volumes

LVM (the Logical Volume Manager) puts disks or partitions, called physical
volumes, into a pool called a volume group, and cuts logical volumes out
of the pool. A logical volume works like a partition, but it can be grown
later, even across several disks, without unmounting it. The order is
always the same: physical volume, volume group, logical volume, file
system, mount.

## A physical volume
Make the whole disk `/dev/vdc` an LVM physical volume (PV). This writes a small LVM label on it, so that LVM can use it. Check it yourself: `pvs` lists /dev/vdc.

> `pvcreate /dev/vdc` labels the disk. A partition works too (`pvcreate
> /dev/vdb2`); on the exam, use what the task names. `pvs` lists
> physical volumes in short form and `pvdisplay` in detail.

```hint
LVM's commands start with what they make: pv, vg, lv. `pvs` lists physical volumes.
```

```check
# why: /dev/vdc is not an LVM physical volume
pvs /dev/vdc >/dev/null 2>&1
```

```solution
pvcreate /dev/vdc
```

## A volume group, 16 MiB extents
Make the volume group `vg_data` from `/dev/vdc`, with physical extents of 16 MiB. The extent is the unit LVM hands out space in, and tasks that size volumes "in extents" depend on it. Check it yourself: `vgdisplay vg_data` shows "PE Size 16.00 MiB".

> `vgcreate NAME PV...` makes a volume group; `-s SIZE` sets the extent
> size (4 MiB when not given), and it cannot be changed later:
>
> ```
> vgcreate -s 16M vg_data /dev/vdc
> ```
>
> `vgs` shows each group's size and free space.

```hint
`vgcreate` takes the extent size as an option. `vgdisplay` shows PE Size.
```

```check
# why: vg_data is missing or its extents are not 16 MiB
[ "$(vgs --noheadings --units m -o vg_extent_size vg_data | tr -d ' ')" = 16.00m ]
```

```solution
vgcreate -s 16M vg_data /dev/vdc
```

## A volume of 50 extents
Make the logical volume `lv_data` in `vg_data`, 50 extents in size. With 16 MiB extents that is 800 MiB; tasks give either a size or a count, and the option differs. Check it yourself: `lvs vg_data` shows lv_data at 800.00m.

> `lvcreate` sizes a volume with `-L` (a size: `-L 800M`) or `-l` (a
> number of extents: `-l 50`, or a share: `-l 100%FREE`), and names it
> with `-n`:
>
> ```
> lvcreate -l 50 -n lv_data vg_data
> ```
>
> The volume appears as `/dev/vg_data/lv_data` (and as
> `/dev/mapper/vg_data-lv_data`, the same thing).

```hint
`lvcreate` has one option for a size in extents and another for a size in MiB or GiB.
```

```check
# why: vg_data/lv_data is missing or not 50 extents (800 MiB)
[ "$(lvs --noheadings --units m -o lv_size vg_data/lv_data | tr -d ' ')" = 800.00m ]
```

```solution
lvcreate -y -l 50 -n lv_data vg_data
```

## ext4, mounted for good
Make an ext4 file system on `lv_data` and mount it at `/mnt/lvdata` from `/etc/fstab`, by its `/dev/vg_data/lv_data` name or by UUID, and mount it now too. A logical volume's name is stable, so unlike a partition's it is safe to use in fstab. Check it yourself: `findmnt /mnt/lvdata` and `mount -a` without errors.

> The same steps as for a partition:
>
> ```
> mkfs.ext4 /dev/vg_data/lv_data
> mkdir -p /mnt/lvdata
> echo '/dev/vg_data/lv_data /mnt/lvdata ext4 defaults 0 0' >> /etc/fstab
> systemctl daemon-reload
> mount -a
> ```
>
> Use `>>` to add the line: `>` would replace the whole of fstab, and
> the next boot would fail.

```hint
A logical volume is a device like a partition: `/dev/VG/LV`. Make the file system, then the folder, then the fstab line.
```

```check
# why: lv_data is not mounted at /mnt/lvdata as ext4, or not in fstab
findmnt -rno SOURCE,FSTYPE /mnt/lvdata | grep -qx '/dev/mapper/vg_data-lv_data ext4' &&
grep -Eq '[[:space:]]/mnt/lvdata/?[[:space:]]+ext4[[:space:]]' /etc/fstab
```

```solution
mkfs.ext4 -q /dev/vg_data/lv_data
mkdir -p /mnt/lvdata
echo '/dev/vg_data/lv_data /mnt/lvdata ext4 defaults 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/lvdata
```

## After a reboot
Reboot server. When it is back, `/mnt/lvdata` should be mounted by itself. Check it yourself, after logging in again: `df -h /mnt/lvdata` shows about 800M.

> If it is not mounted, `journalctl -b -u mnt-lvdata.mount` shows why:
> systemd names each mount unit after its path.

```hint
fstab again: what is not there is not mounted after a reboot. `mount -a` first.
```

```check rebooted
# why: server has not rebooted yet, or /mnt/lvdata did not come back mounted
findmnt -rno SOURCE /mnt/lvdata | grep -qx /dev/mapper/vg_data-lv_data
```

```solution
systemctl reboot
```
