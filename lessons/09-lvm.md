---
title: Logical volumes
section: Local storage
learn: pvcreate, vgcreate with an extent size, lvcreate by extents, ext4, fstab
lab: clean
---
# Logical volumes

LVM puts disks (physical volumes) into a pool (a volume group) and cuts
volumes from it (logical volumes) that can grow later.

## A physical volume
Make `/dev/vdc` (the whole disk) an LVM physical volume.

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
Make the volume group `vg_data` from `/dev/vdc`, with physical extents of 16 MiB.

> `vgcreate -s 16M vg_data /dev/vdc`. `vgdisplay vg_data` shows "PE Size".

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
Make the logical volume `lv_data` in `vg_data`, 50 extents in size.

> `lvcreate -l 50 -n lv_data vg_data`: `-l` counts extents, `-L` sizes.
> 50 extents of 16 MiB is 800 MiB.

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
Make an ext4 file system on it, and mount it at `/mnt/lvdata` from `/etc/fstab` (by its `/dev/vg_data/lv_data` name or by UUID), mounted now.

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
Reboot server. When it is back, `/mnt/lvdata` should be mounted by itself.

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
