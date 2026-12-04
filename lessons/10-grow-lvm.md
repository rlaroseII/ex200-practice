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

```check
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

```check
[ "$(pvs --noheadings -o vg_name /dev/vdd | tr -d ' ')" = vg_data ]
```

```solution
vgextend vg_data /dev/vdd
```

## All of it
Grow `lv_data` to use every free extent in `vg_data`, its file system too.

> `lvextend -r -l +100%FREE vg_data/lv_data`.

```check
[ "$(vgs --noheadings -o vg_free_count vg_data | tr -d ' ')" = 0 ] &&
[ "$(df -BM --output=size /mnt/lvdata | tail -1 | tr -dc 0-9)" -gt 2500 ] &&
sha256sum -c --status /root/.keep.sum
```

```solution
lvextend -r -l +100%FREE vg_data/lv_data
```

## After a reboot
Reboot server. The volume should be mounted, its size kept, and `keep.txt` unchanged.

```check rebooted
findmnt -rno SOURCE /mnt/lvdata | grep -qx /dev/mapper/vg_data-lv_data &&
sha256sum -c --status /root/.keep.sum
```

```solution
systemctl reboot
```
