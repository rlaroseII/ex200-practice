---
title: Users and groups
section: Users and groups
learn: groupadd with a GID, useradd with groups, a UID and a shell, passwords
lab: clean
---
# Users and groups

The exam's user tasks are short and exact: a group with this GID, a user
in these groups, one who may not log in. Read each task twice.

## A group with a set GID
Make the group `sysadmins`, with GID `2000`.

```hint
`groupadd` takes an option for the group's number. `getent group NAME` shows it.
```

```check
# why: the group sysadmins does not exist with GID 2000
[ "$(getent group sysadmins | cut -d: -f3)" = 2000 ]
```

```solution
groupadd -g 2000 sysadmins
```

## Users in it
Make the users `natasha` and `harry`, each with `sysadmins` as a secondary group.

> `useradd -G GROUP` sets secondary groups; `-g` would set the primary one.
> `usermod -aG` adds a group to a user who exists (without `-a` it
> replaces their groups). `id USER` shows them.

```hint
`useradd` has one option for the primary group and another for secondary ones. `id NAME` shows both.
```

```check
# why: natasha and harry are not both users with sysadmins as a secondary group
for u in natasha harry; do id -nG "$u" | tr ' ' '\n' | grep -qx sysadmins || exit 1; done
```

```solution
useradd -G sysadmins natasha
useradd -G sysadmins harry
```

## One who may not log in
Make the user `sarah`, with no interactive shell (`/sbin/nologin`), and not in `sysadmins`.

```hint
A user's shell is set when the user is made (or changed later with `usermod`). `cat /etc/shells` lists the shells; nologin is not one you log in with.
```

```check
# why: sarah is missing, has a login shell, or is in sysadmins
case "$(getent passwd sarah | cut -d: -f7)" in /sbin/nologin|/usr/sbin/nologin) ;; *) exit 1 ;; esac
! id -nG sarah | tr ' ' '\n' | grep -qx sysadmins
```

```solution
useradd -s /sbin/nologin sarah
```

## A set UID
Make the user `alex` with UID `3456`.

```hint
`useradd` takes the user's number as an option. `id` shows it.
```

```check
# why: alex does not exist with UID 3456
[ "$(id -u alex)" = 3456 ]
```

```solution
useradd -u 3456 alex
```

## Passwords
Give `natasha`, `harry`, `sarah` and `alex` each a password (any).

> `passwd USER` asks; `echo 'USER:PASSWORD' | chpasswd` does not. In
> /etc/shadow a set password starts with `$`; `!` or `!!` means none.

```hint
`passwd NAME` asks; `chpasswd` reads `name:password` lines, for several at once.
```

```check
# why: not every one of natasha, harry, sarah and alex has a password set
for u in natasha harry sarah alex; do
    awk -F: -v u="$u" '$1 == u { ok = ($2 ~ /^\$/) } END { exit !ok }' /etc/shadow || exit 1
done
```

```solution
for u in natasha harry sarah alex; do echo "$u:Practice-2026" | chpasswd; done
```
