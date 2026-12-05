---
title: NFS and autofs
section: File systems
learn: showmount, an NFS mount in fstab, autofs master and map files, wildcard maps
lab: clean
---
# NFS and autofs

infra exports `/exports/shared` and `/exports/home` (with
`remoteuser1` and `remoteuser2` in it) to the lab network. A mount in
fstab is there from boot; autofs mounts a share the moment someone uses
the path, and lets it go when nobody does.

> `showmount -e infra` lists the exports (nfs-utils). `mount -t nfs
> infra:/exports/shared /mnt/x` tries one by hand.

## A share in fstab
Mount `infra:/exports/shared` at `/mnt/shared`, from fstab, now and at every boot.

> `infra.lab.example:/exports/shared /mnt/shared nfs defaults,_netdev 0
> 0`: `_netdev` waits for the network (systemd also guesses it for nfs).

```check
grep -Eq '^[[:space:]]*infra(\.lab\.example)?:/exports/shared/?[[:space:]]+/mnt/shared/?[[:space:]]+nfs4?[[:space:]]' /etc/fstab &&
findmnt -rno FSTYPE,SOURCE /mnt/shared | grep -Eq '^nfs4? infra(\.lab\.example)?:/exports/shared$' &&
grep -q 'shared from infra' /mnt/shared/README
```

```solution
mkdir -p /mnt/shared
echo 'infra.lab.example:/exports/shared /mnt/shared nfs defaults,_netdev 0 0' >> /etc/fstab
systemctl daemon-reload
mount /mnt/shared
```

## Homes, on demand
With autofs, make `/remote/USER` mount `infra:/exports/home/USER` for any user's folder there (one map line for all), when it is used. autofs runs now and at boot.

> `/etc/auto.master.d/remote.autofs`: `/remote /etc/auto.remote`. Then
> `/etc/auto.remote`: `* -rw,sync infra.lab.example:/exports/home/&`
> (`*` is the name asked for, `&` puts it in the path). `systemctl
> enable --now autofs`. `ls /remote` shows nothing until you `cd` into a
> name: that is autofs at work.

```check
systemctl is-active -q autofs && systemctl is-enabled -q autofs &&
grep -q "remoteuser1's home" /remote/remoteuser1/WELCOME 2>/dev/null &&
grep -q "remoteuser2's home" /remote/remoteuser2/WELCOME 2>/dev/null &&
findmnt -rno FSTYPE /remote/remoteuser1 | grep -Eq '^nfs4?$'
```

```solution
echo '/remote /etc/auto.remote' > /etc/auto.master.d/remote.autofs
echo '* -rw,sync infra.lab.example:/exports/home/&' > /etc/auto.remote
systemctl enable --now autofs
systemctl restart autofs
```

## After a reboot
Reboot server. When it is back, both still work.

```check rebooted
grep -q 'shared from infra' /mnt/shared/README && grep -q "remoteuser1's home" /remote/remoteuser1/WELCOME 2>/dev/null
```

```solution
systemctl reboot
```
