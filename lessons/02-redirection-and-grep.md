---
title: Redirection and grep
section: Essential tools
learn: >, >>, 2>, pipes, grep with a regular expression
lab: clean
---
# Redirection and grep

Every command has three streams: standard input (what it reads), standard
output (what it prints) and standard error (its complaints). Redirections
send them to files, and a pipe sends one command's output into the next
command's input. Together with `grep`, which keeps only the lines that
match a pattern, they answer most "put the lines that ... into a file"
tasks on the exam.

## Lines that match
As root on server, put every line of `/etc/passwd` that contains `nologin` into `/root/nologin.txt`, in the order they appear. This is the basic shape of many exam tasks: filter a file, save the result. Check it yourself: `cat /root/nologin.txt` shows only lines with nologin in them.

> `grep PATTERN FILE` prints each line of FILE that contains PATTERN, in
> the file's order. `> OUT` sends that output into OUT, making it or
> replacing what was in it:
>
> ```
> grep nologin /etc/passwd > /root/nologin.txt
> ```
>
> Useful options: `-i` ignores case, `-v` prints the lines that do not
> match, `-n` adds line numbers, `-r` searches every file under a
> folder.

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
Add the output of the `hostname` command to the end of `/root/nologin.txt`, keeping the lines already in it. Using `>` here would wipe the file: the point of this step is the difference between the two redirections. Check it yourself: `tail -2 /root/nologin.txt` shows the last nologin line, then the host name.

> `>` truncates the file first; `>>` opens it for appending and adds to
> the end. `hostname >> /root/nologin.txt` keeps everything that was
> there.
>
> A safety habit for the exam: `set -o noclobber` makes `>` refuse to
> overwrite an existing file (`>|` forces it). Not needed here, but it
> has saved many people's work.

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
Run `ls /root /nowhere` and send only its error message to `/root/errors.txt`, while the listing of /root still appears on the screen. Programs write errors on a separate stream, so that a script's output is not mixed with its complaints. Check it yourself: `cat /root/errors.txt` holds the "No such file or directory" line, and nothing from /root.

> Each stream has a number: 0 is input, 1 output, 2 errors. A
> redirection can name the stream it moves: `2> FILE` sends only the
> errors, `> FILE` (the same as `1> FILE`) only the output, and `&>
> FILE` both into one file. `2> /dev/null` throws errors away, which is
> handy with `find` over folders you may not read.
>
> ```
> ls /root /nowhere 2> /root/errors.txt
> ```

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
Put every line of `/etc/services` that starts with `ssh` into `/root/ssh-services.txt`. A plain `grep ssh` would also catch lines that merely mention ssh somewhere; an anchor makes the match exact. Check it yourself: every line of `cat /root/ssh-services.txt` begins with ssh.

> grep's patterns are regular expressions, where some characters have
> special meanings. `^` matches the start of a line and `$` its end, so
> `^ssh` is "ssh at the very start" and `bash$` is "bash at the very
> end". `.` is any one character, `.*` any run of characters, and
> `[0-9]` one digit. Quote the pattern so the shell leaves it alone:
> `grep '^ssh' /etc/services`.
>
> `grep -E` (extended) lets you write `a|b` (either), `x+` (one or more)
> and `x?` (optional) without backslashes. `man 7 regex` lists it all.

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
Put the number of lines in `/etc/passwd` whose shell is `/bin/bash` into `/root/bash-users.txt`, just the number. The shell is the last field of each line, so anchor the match to the end of the line. Check it yourself: `cat /root/bash-users.txt` shows one number, the same as `grep -c '/bin/bash$' /etc/passwd`.

> Two ways to count: `grep -c PATTERN FILE` prints how many lines
> matched, or a pipe sends grep's lines to `wc -l`, which counts lines.
> A pipe `|` connects one command's output to the next command's input,
> so small tools combine:
>
> ```
> grep -c '/bin/bash$' /etc/passwd > /root/bash-users.txt
> grep '/bin/bash$' /etc/passwd | wc -l > /root/bash-users.txt
> ```
>
> Without the `$` anchor, a line whose shell is `/bin/bash-something`
> would also count.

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
