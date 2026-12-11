---
title: NFS and autofs
section: File systems
learn: showmount, an NFS mount in fstab, autofs master and map files, wildcard maps
lab: clean
---
# NFS and autofs

infra exports two folders over NFS to the lab network: `/exports/shared`,
and `/exports/home` with the users `remoteuser1` and `remoteuser2` in it.
There are two ways to use them. A mount in fstab is there from boot,
always. autofs mounts a share the moment someone goes into its path, and
lets it go again when nobody uses it, which suits home folders: hundreds
of them, each mounted only while used.

> `showmount -e infra` lists what a server exports (it is in nfs-utils).
> `mount -t nfs infra:/exports/shared /mnt/x` tries one by hand, which
> is a good first test before writing fstab.

## A share in fstab
Mount `infra:/exports/shared` at `/mnt/shared`, from fstab, now and at every boot. Check it yourself: `findmnt /mnt/shared` shows an nfs4 mount from infra, and `ls /mnt/shared` shows its files.

> The fstab line names the server and its path, then the mount point:
>
> ```
> infra.lab.example:/exports/shared  /mnt/shared  nfs  defaults,_netdev  0 0
> ```
>
> `_netdev` marks it as needing the network, so the boot waits for the
> network before mounting it (systemd also guesses that for nfs). Then
> `mkdir -p /mnt/shared`, `systemctl daemon-reload` and `mount -a`.

```hint
`showmount -e infra` lists what infra exports. An NFS fstab line names HOST:/path, with type nfs; `_netdev` waits for the network.
```

```check
# why: infra's /exports/shared is not mounted at /mnt/shared from fstab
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
With autofs, make `/remote/USER` mount `infra:/exports/home/USER` for any user's folder there, with one map line for all of them, mounted when it is used. autofs must be running now and start at boot. Check it yourself: `ls /remote/remoteuser1` shows its files, and `findmnt /remote/remoteuser1` shows it mounted.

> autofs needs two things: a master entry, which says which folder it
> manages and which map file describes it, and the map itself.
>
> `/etc/auto.master.d/remote.autofs` (the name must end in `.autofs`):
>
> ```
> /remote  /etc/auto.remote
> ```
>
> `/etc/auto.remote`:
>
> ```
> *  -rw,sync  infra.lab.example:/exports/home/&
> ```
>
> `*` matches any name asked for under /remote, and `&` puts that name
> into the path. Then `systemctl enable --now autofs` (install it first
> if needed: `dnf install autofs`). `ls /remote` shows nothing until you
> go into a name: that is autofs at work, not a fault.

```hint
autofs: a master entry (in `/etc/auto.master.d/NAME.autofs`) names a folder and a map file; in the map, `*` is the name asked for and `&` puts it in the path. Then the autofs service.
```

```check
# why: autofs is not running and enabled, or /remote/remoteuser1 and remoteuser2 do not mount from infra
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
Reboot server. When it is back, both should still work: /mnt/shared mounted from boot, and /remote/USER on demand. Check it yourself: `findmnt /mnt/shared` and `ls /remote/remoteuser2`.

> If the fstab mount is missing, `journalctl -b -u mnt-shared.mount`
> shows why. If autofs does nothing, `systemctl status autofs`.

```hint
autofs must be enabled, and the fstab line right. `ls /remote/remoteuser1` should trigger the mount.
```

```check rebooted
# why: server has not rebooted yet, or the share or the autofs homes did not come back
grep -q 'shared from infra' /mnt/shared/README && grep -q "remoteuser1's home" /remote/remoteuser1/WELCOME 2>/dev/null
```

```solution
systemctl reboot
```
