---
title: Links and find
section: Essential tools
learn: hard and symbolic links, find by size, type and name
lab: clean
---
# Links and find

A hard link is a second name for the same file (the same inode); a
symbolic link is a small file that names another path.

## A hard link
Make `/root/original` with any text in it, then `/root/hard`: a hard link to it.

> `ln TARGET NAME`. `ls -li` shows the inode number: the same for both.

```check
[ -f /root/original ] && [ ! -L /root/hard ] &&
[ "$(stat -c %i /root/original)" = "$(stat -c %i /root/hard)" ]
```

```solution
echo original > /root/original
ln /root/original /root/hard
```

## A symbolic link
Make `/root/soft`, a symbolic link to `/root/original`.

> `ln -s TARGET NAME`. Remove the target and a symbolic link dangles; a
> hard link keeps the data.

```check
[ -L /root/soft ] && [ "$(readlink -f /root/soft)" = /root/original ]
```

```solution
ln -s /root/original /root/soft
```

## Find by size
List every regular file under `/usr/bin` larger than 1 MiB, one full path per line, in `/root/big.txt` (any order).

> `find DIR -type f -size +1M`. `find` prints full paths when given one.

```check
[ -s /root/big.txt ] && diff <(find /usr/bin -type f -size +1M | sort) <(sort /root/big.txt) >/dev/null
```

```solution
find /usr/bin -type f -size +1M > /root/big.txt
```

## Find and copy
Copy every file under `/etc` whose name ends in `.repo` into `/root/repos/` (make the folder).

> `find /etc -name '*.repo' -exec cp {} /root/repos/ \;`. Quote the
> pattern, or the shell expands it first.

```check
n=$(find /etc -type f -name '*.repo' | wc -l)
[ "$n" -gt 0 ] || exit 1
for f in $(find /etc -type f -name '*.repo'); do cmp -s "$f" "/root/repos/$(basename "$f")" || exit 1; done
```

```solution
mkdir -p /root/repos
find /etc -type f -name '*.repo' -exec cp {} /root/repos/ \;
```
