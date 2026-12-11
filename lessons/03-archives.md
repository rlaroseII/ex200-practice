---
title: Archives and compression
section: Essential tools
learn: tar with gzip and bzip2, extracting one file
lab: clean
---
# Archives and compression

`tar` packs many files and folders into one archive file, keeping their
names, owners and permissions, and can compress it on the way: `-z` with
gzip (`.tar.gz`), `-j` with bzip2 (`.tar.bz2`) and `-J` with xz
(`.tar.xz`). The exam asks for backups made this way, and for single files
taken back out.

## A gzip archive
Make `/root/etc.tar.gz`: all of `/etc`, as a tar archive compressed with gzip. A tar of /etc is the classic quick backup before a risky change. Check it yourself: `tar -tzf /root/etc.tar.gz | head` lists its contents, each path starting with `etc/`.

> tar's main letters: `c` creates an archive, `x` extracts one, `t`
> lists what is in one; `f NAME` says which archive file (always last
> before the name), `v` lists the files as it goes, and `z`, `j` or `J`
> choose the compression:
>
> ```
> tar -czf /root/etc.tar.gz /etc
> ```
>
> tar drops the leading `/` from what it stores, so `/etc/hosts` is kept
> as `etc/hosts`: extracting it later cannot overwrite the live file by
> accident. It says so once ("Removing leading `/'").

```hint
`tar` creates (`c`) a file (`f`); one more letter picks gzip. The name ends in .tar.gz.
```

```check
# why: /root/etc.tar.gz is missing, not gzip-compressed, or does not hold etc/hosts
[ "$(head -c2 /root/etc.tar.gz | od -An -tx1 | tr -d ' \n')" = 1f8b ] &&
tar -tzf /root/etc.tar.gz | grep -qx 'etc/hosts'
```

```solution
tar -czf /root/etc.tar.gz /etc 2>/dev/null
```

## A bzip2 archive
Make `/root/sysconfig.tar.bz2`: the folder `/etc/sysconfig`, compressed with bzip2 instead of gzip. Only the compression letter changes. Check it yourself: `file /root/sysconfig.tar.bz2` says bzip2 compressed data.

> `j` picks bzip2: `tar -cjf /root/sysconfig.tar.bz2 /etc/sysconfig`.
> The name does not choose the compression, the letter does: a file
> named `.bz2` made with `z` is still gzip inside, and `file` would say
> so. bzip2 is smaller and slower than gzip; xz (`J`) smaller and slower
> still.

```hint
The same as gzip, with the letter that picks bzip2 instead.
```

```check
# why: /root/sysconfig.tar.bz2 is missing, not bzip2-compressed, or does not hold etc/sysconfig
[ "$(head -c3 /root/sysconfig.tar.bz2)" = BZh ] &&
tar -tjf /root/sysconfig.tar.bz2 | grep -q '^etc/sysconfig/'
```

```solution
tar -cjf /root/sysconfig.tar.bz2 /etc/sysconfig 2>/dev/null
```

## One file back out
From `/root/etc.tar.gz`, extract only `etc/hosts`, into the folder `/root/restore`, so it lands at `/root/restore/etc/hosts`. Restoring one file without unpacking everything is the everyday use of a backup. Check it yourself: `ls -R /root/restore` shows only etc/hosts.

> To extract only some members, name them after the archive, exactly as
> they are stored (no leading `/`: list them with `tar -tzf` first). `-C
> DIR` changes into DIR before extracting; the folder must already
> exist:
>
> ```
> mkdir -p /root/restore
> tar -xzf /root/etc.tar.gz -C /root/restore etc/hosts
> ```
>
> Without `-C`, tar extracts into the current folder, wherever that
> happens to be.

```hint
tar extracts (`x`) named members only if you name them, as they are stored (no leading /). Another option says which folder to extract into.
```

```check
# why: /root/restore/etc/hosts is missing or differs, or more than that one file came out
cmp -s /root/restore/etc/hosts /etc/hosts && [ ! -e /root/restore/etc/passwd ]
```

```solution
mkdir -p /root/restore
tar -xzf /root/etc.tar.gz -C /root/restore etc/hosts
```
