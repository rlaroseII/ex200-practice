---
title: Redirection and grep
section: Essential tools
learn: >, >>, 2>, pipes, grep with a regular expression
lab: clean
---
# Redirection and grep

Where a command's output goes: a file, the end of a file, or another
command. Errors are a second stream of their own.

## Lines that match
As root on server: put every line of `/etc/passwd` that contains `nologin` into `/root/nologin.txt`, in the order they appear.

> `grep PATTERN FILE > OUT`. `>` makes OUT or replaces what was in it.

```hint
One program prints the lines of a file that contain a word; one sign sends its output into a file.
```

```check
# why: /root/nologin.txt is not exactly the nologin lines of /etc/passwd, in order
grep nologin /etc/passwd | cmp -s - /root/nologin.txt
```

```solution
grep nologin /etc/passwd > /root/nologin.txt
```

## Add to the end
Add the output of `hostname` to the end of `/root/nologin.txt`, keeping what is already in it.

```hint
There are two redirections for output: one replaces the file, the other appends to it.
```

```check
# why: /root/nologin.txt should be those lines, then the hostname on the last line
{ grep nologin /etc/passwd; hostname; } | cmp -s - /root/nologin.txt
```

```solution
hostname >> /root/nologin.txt
```

## Errors, apart
Run `ls /root /nowhere`. Send only its error messages to `/root/errors.txt`; the listing of /root still goes to the screen.

> Output is stream 1, errors stream 2: `2>` sends the errors, `&>` both.

```hint
Programs write errors on stream 2. A redirection can name the stream it moves.
```

```check
# why: /root/errors.txt should hold the error about /nowhere and nothing from the listing
grep -q nowhere /root/errors.txt && ! grep -q nologin.txt /root/errors.txt
```

```solution
ls /root /nowhere 2> /root/errors.txt || true
```

## A pattern at the start of a line
Put every line of `/etc/services` that starts with `ssh` into `/root/ssh-services.txt`.

> In a regular expression `^` is the start of a line and `$` its end.
> `man 7 regex`; `grep -E` for `|`, `+` and `?` without backslashes.

```hint
In a regular expression one character anchors a match to the start of the line (`man 7 regex`).
```

```check
# why: /root/ssh-services.txt is not exactly the lines of /etc/services that start with ssh
grep '^ssh' /etc/services | cmp -s - /root/ssh-services.txt
```

```solution
grep '^ssh' /etc/services > /root/ssh-services.txt
```

## Count with a pipe
Put the number of lines in `/etc/passwd` whose shell is `/bin/bash` into `/root/bash-users.txt` (just the number).

> `grep -c` counts, or `grep ... | wc -l`. `$` anchors the end.

```hint
Anchor the shell at the end of the line, then count the matching lines: grep has an option for that, or pipe to `wc`.
```

```check
# why: /root/bash-users.txt does not hold the right count (the number alone)
[ "$(tr -d '[:space:]' < /root/bash-users.txt)" = "$(grep -c '/bin/bash$' /etc/passwd)" ]
```

```solution
grep -c '/bin/bash$' /etc/passwd > /root/bash-users.txt
```
