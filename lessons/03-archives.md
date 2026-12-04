---
title: Archives and compression
section: Essential tools
learn: tar with gzip and bzip2, extracting one file
lab: clean
---
# Archives and compression

tar makes one file of many; `-z` (gzip), `-j` (bzip2) and `-J` (xz)
compress it on the way.

## A gzip archive
Make `/root/etc.tar.gz`: all of `/etc`, as a gzip-compressed tar archive.

> `tar -czf ARCHIVE WHAT`: c create, z gzip, f the file name. `tar` drops
> the leading `/` from what it stores, so /etc/hosts is kept as etc/hosts.

```check
[ "$(head -c2 /root/etc.tar.gz | od -An -tx1 | tr -d ' \n')" = 1f8b ] &&
tar -tzf /root/etc.tar.gz | grep -qx 'etc/hosts'
```

```solution
tar -czf /root/etc.tar.gz /etc 2>/dev/null
```

## A bzip2 archive
Make `/root/sysconfig.tar.bz2`: `/etc/sysconfig`, compressed with bzip2.

```check
[ "$(head -c3 /root/sysconfig.tar.bz2)" = BZh ] &&
tar -tjf /root/sysconfig.tar.bz2 | grep -q '^etc/sysconfig/'
```

```solution
tar -cjf /root/sysconfig.tar.bz2 /etc/sysconfig 2>/dev/null
```

## One file back out
From `/root/etc.tar.gz`, extract only `etc/hosts`, into `/root/restore` (so it lands at `/root/restore/etc/hosts`).

> `-x` extracts, `-C DIR` first changes to DIR (it must exist), and naming
> a member extracts only that one. `tar -tzf` lists what is inside.

```check
cmp -s /root/restore/etc/hosts /etc/hosts && [ ! -e /root/restore/etc/passwd ]
```

```solution
mkdir -p /root/restore
tar -xzf /root/etc.tar.gz -C /root/restore etc/hosts
```
