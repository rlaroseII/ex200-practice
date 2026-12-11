---
title: Grow a volume, keep its data
section: Local storage
learn: lvextend with the file system, vgextend, nothing lost
lab: clean
---
# Grow a volume, keep its data

Server starts this lesson with the volume group `vg_data` on `/dev/vdc`,
and in it a 400 MiB logical volume `lv_data`, formatted ext4, mounted at
`/mnt/lvdata` from fstab, with a file in it. The task: give it more room
without unmounting it and without losing the file, first from free space
in the group, then from a disk added to the group. Growing a volume is two
jobs, the volume and the file system on it, and forgetting the second is
the classic mistake.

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
Grow `lv_data` to 1200 MiB, and its file system with it, while it stays mounted. Check it yourself: `lvs vg_data` shows 1.17g (1200 MiB), and `df -h /mnt/lvdata` shows about the same; if df still shows the old size, the file system was not grown.

> `lvextend` grows the volume; `-r` (resize) grows the file system on it
> in the same command, with `resize2fs` for ext4 or `xfs_growfs` for
> XFS:
>
> ```
> lvextend -r -L 1200M vg_data/lv_data
> ```
>
> `-L 1200M` means "to 1200 MiB"; `-L +800M` would mean "by 800 MiB
> more". If you forgot `-r`, `resize2fs /dev/vg_data/lv_data` (ext4) or
> `xfs_growfs /mnt/lvdata` (XFS, by its mount point) does the second
> half.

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
Add the disk `/dev/vdd` to `vg_data`. When a group runs out of space, a new disk extends it, and every volume in it can then grow into the new space. Check it yourself: `vgs vg_data` shows #PV 2 and more free space.

> `vgextend vg_data /dev/vdd` adds the disk; it makes it a physical
> volume first if it is not one yet. `pvs` shows which group each
> physical volume belongs to. `vgreduce` takes one out again, once
> nothing is on it (`pvmove` moves data off it first).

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
Grow `lv_data` to use every free extent left in `vg_data`, its file system too. When a task says "all the remaining space", count extents rather than guessing a size. Check it yourself: `vgs vg_data` shows VFree 0, and `df -h /mnt/lvdata` shows the larger size.

> `-l +100%FREE` adds all of the group's free extents:
>
> ```
> lvextend -r -l +100%FREE vg_data/lv_data
> ```
>
> Note the `+`: `-l 100%FREE` without it would ask for a size equal to
> the free space, which is smaller than the volume already is.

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
Reboot server. When it is back, the volume should be mounted, its new size kept, and `keep.txt` unchanged. Growing in place never touches the data already there. Check it yourself: `df -h /mnt/lvdata` and `cat /mnt/lvdata/keep.txt`.

> The size of a volume and its file system is stored on disk, so a
> reboot cannot undo it; what the reboot tests is that fstab still
> mounts it.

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
