---
title: Links and find
section: Essential tools
learn: hard and symbolic links, find by size, type and name
lab: clean
---
# Links and find

Two kinds of link, and the tool that finds files by anything about them. A
hard link is a second name for the very same file: both names lead to the
same data (the same inode), and the data stays until the last name is
removed. A symbolic link is a small file that contains another path; the
system follows it, and it breaks if that path goes away. `find` searches a
folder tree by name, type, size, owner, age and more, and can act on each
file it finds.

## A hard link
Make the file `/root/original` with any text in it, then `/root/hard`, a hard link to it. Check it yourself: `ls -li /root/original /root/hard` shows the same inode number (the first column) for both, and a link count of 2.

> `ln TARGET NAME` makes a hard link (the default). Both names are
> equal: neither is the "real" one. `ls -li` shows the inode number
> first and the link count after the permissions.
>
> Hard links cannot cross file systems (an inode number only means
> something on its own file system) and cannot point to folders.

```hint
`ln` makes hard links by default. `ls -li` shows two names with one inode number.
```

```check
# why: /root/hard is not a hard link to /root/original (same inode, not a symlink)
[ -f /root/original ] && [ ! -L /root/hard ] &&
[ "$(stat -c %i /root/original)" = "$(stat -c %i /root/hard)" ]
```

```solution
echo original > /root/original
ln /root/original /root/hard
```

## A symbolic link
Make `/root/soft`, a symbolic link to `/root/original`. Unlike a hard link, it can point across file systems and to folders. Check it yourself: `ls -l /root/soft` shows `soft -> /root/original`, and `cat /root/soft` shows the original's text.

> `ln -s TARGET NAME` makes a symbolic (soft) link. Give the target as
> an absolute path unless you mean it to be relative to where the link
> lives. `readlink -f NAME` shows where it finally leads.
>
> If the target is removed, a symbolic link dangles (`ls` shows it in
> red and `cat` fails), while a hard link keeps the data alive.

```hint
`ln` with one option makes a symbolic link instead. `ls -l` shows where it points.
```

```check
# why: /root/soft is not a symbolic link to /root/original
[ -L /root/soft ] && [ "$(readlink -f /root/soft)" = /root/original ]
```

```solution
ln -s /root/original /root/soft
```

## Find by size
List every regular file under `/usr/bin` larger than 1 MiB, one full path per line, into `/root/big.txt`, in any order. `find` combines tests, and each test narrows the result. Check it yourself: `head /root/big.txt`, and `ls -lh` on a line or two shows sizes over 1M.

> `find WHERE TESTS` prints every path under WHERE that passes all the
> tests. `-type f` keeps regular files (`d` folders, `l` symbolic
> links); `-size +1M` keeps those larger than 1 MiB (`-1M` smaller, `k`
> and `G` other units). It prints full paths when WHERE is a full path:
>
> ```
> find /usr/bin -type f -size +1M > /root/big.txt
> ```
>
> Other tests you will meet: `-name`, `-user`, `-perm`, `-mtime -7`
> (changed in the last 7 days).

```hint
`find` can test a file's type and its size; a + before the size means larger than. Its output is already one path per line.
```

```check
# why: /root/big.txt does not list exactly the files over 1 MiB under /usr/bin
[ -s /root/big.txt ] && diff <(find /usr/bin -type f -size +1M | sort) <(sort /root/big.txt) >/dev/null
```

```solution
find /usr/bin -type f -size +1M > /root/big.txt
```

## Find and copy
Copy every file under `/etc` whose name ends in `.repo` into the folder `/root/repos/` (make the folder first). Finding files and doing something to each is a common exam task. Check it yourself: `ls /root/repos` lists .repo files.

> `-name 'PATTERN'` matches the file's name with wildcards; quote the
> pattern, or the shell expands `*.repo` in the current folder before
> find ever sees it. `-exec COMMAND {} \;` runs COMMAND on each file
> found, with `{}` replaced by its path:
>
> ```
> mkdir -p /root/repos
> find /etc -name '*.repo' -exec cp {} /root/repos/ \;
> ```
>
> `-exec ... {} +` runs the command once with many files at a time,
> which is faster for large results.

```hint
`find` can match names with a quoted wildcard and run a command on each file it finds (`-exec ... {} \;`).
```

```check
# why: /root/repos/ does not hold a copy of every .repo file under /etc
n=$(find /etc -type f -name '*.repo' | wc -l)
[ "$n" -gt 0 ] || exit 1
for f in $(find /etc -type f -name '*.repo'); do cmp -s "$f" "/root/repos/$(basename "$f")" || exit 1; done
```

```solution
mkdir -p /root/repos
find /etc -type f -name '*.repo' -exec cp {} /root/repos/ \;
```
