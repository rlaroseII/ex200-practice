---
title: Grow a volume, keep its data
section: Local storage
learn: lvextend with the file system, vgextend, nothing lost
lab: clean
---
# Grow a volume, keep its data

Server starts this lesson with `vg_data` on `/dev/vdc` and a 400 MiB
`lv_data`, ext4, mounted at `/mnt/lvdata`, with a file in it. Grow it
without unmounting it and without losing the file.

```setup
pvcreate -q /dev/vdc
vgcreate -q -s 16M vg_data /dev/vdc
lvcreate -q -y -L 400M -n lv_data vg_data
mkfs.ext4 -q /dev/vg_data/lv_data
mkdir -p /mnt/lvdata
echo '/dev/vg_data/lv_data /mnt/lvdata ext4 defaults 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/lvdata
echo "keep me" > /mnt/lvdata/keep.txt
sha256sum /mnt/lvdata/keep.txt > /root/.keep.sum
```

## Grow it to 1200 MiB
Grow `lv_data` to 1200 MiB, and its file system with it, while it stays mounted.

> `lvextend -r -L 1200M vg_data/lv_data`: `-r` grows the file system
> too (resize2fs for ext4, xfs_growfs for XFS). Forget `-r` and `df`
> still shows the old size.

```hint
`lvextend` grows the volume; one of its options grows the file system in the same command.
```

```check
# why: lv_data is not 1200 MiB, its file system did not grow with it, or keep.txt changed
[ "$(lvs --noheadings --units m -o lv_size vg_data/lv_data | tr -d ' ')" = 1200.00m ] &&
[ "$(df -BM --output=size /mnt/lvdata | tail -1 | tr -dc 0-9)" -gt 1100 ] &&
sha256sum -c --status /root/.keep.sum
```

```solution
lvextend -r -L 1200M vg_data/lv_data
```

## Another disk in the group
Add `/dev/vdd` to `vg_data`.

> `vgextend vg_data /dev/vdd` (it makes vdd a physical volume first).

```hint
A disk joins a group with the vg command that extends it (it makes the physical volume if needed).
```

```check
# why: /dev/vdd is not in vg_data
[ "$(pvs --noheadings -o vg_name /dev/vdd | tr -d ' ')" = vg_data ]
```

```solution
vgextend vg_data /dev/vdd
```

## All of it
Grow `lv_data` to use every free extent in `vg_data`, its file system too.

> `lvextend -r -l +100%FREE vg_data/lv_data`.

```hint
`lvextend -l` takes extents, and percentages of what is free too.
```

```check
# why: vg_data still has free extents, the file system did not grow, or keep.txt changed
[ "$(vgs --noheadings -o vg_free_count vg_data | tr -d ' ')" = 0 ] &&
[ "$(df -BM --output=size /mnt/lvdata | tail -1 | tr -dc 0-9)" -gt 2500 ] &&
sha256sum -c --status /root/.keep.sum
```

```solution
lvextend -r -l +100%FREE vg_data/lv_data
```

## After a reboot
Reboot server. The volume should be mounted, its size kept, and `keep.txt` unchanged.

```hint
Nothing new to do: check `lvs` and `df -h /mnt/lvdata` before you reboot.
```

```check rebooted
# why: server has not rebooted yet, the volume is not mounted, or keep.txt changed
findmnt -rno SOURCE /mnt/lvdata | grep -qx /dev/mapper/vg_data-lv_data &&
sha256sum -c --status /root/.keep.sum
```

```solution
systemctl reboot
```
