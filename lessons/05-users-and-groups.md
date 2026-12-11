---
title: Users and groups
section: Users and groups
learn: groupadd with a GID, useradd with groups, a UID and a shell, passwords
lab: clean
---
# Users and groups

User and group tasks on the exam are short and exact: a group with this
number, a user in these groups, one who may not log in, one with this UID.
Graders check the exact values, so read each task twice. Accounts live in
`/etc/passwd` (users), `/etc/group` (groups) and `/etc/shadow`
(passwords); the commands below edit those files safely for you.

## A group with a set GID
Make the group `sysadmins` with the group ID (GID) `2000`. Group numbers matter when files are shared between machines, so tasks often fix them. Check it yourself: `getent group sysadmins` shows `sysadmins:x:2000:`.

> `groupadd NAME` makes a group with the next free number; `-g GID` sets
> the number yourself. `groupmod -g` changes it later, and `groupdel`
> removes the group.
>
> `getent group NAME` looks the group up the way programs do (local
> files, or a directory service if there is one), which makes it a
> better check than reading /etc/group.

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
Make the users `natasha` and `harry`, each with `sysadmins` as a secondary (supplementary) group. Their primary group stays their own; the secondary one adds sysadmins' access. Check it yourself: `id natasha` lists sysadmins under groups.

> Every user has one primary group (the group their new files get) and
> any number of secondary groups. `useradd -G GROUP NAME` sets the
> secondary groups (a comma-separated list for several); `-g` would set
> the primary one, which is not what the task asks.
>
> For a user who already exists, `usermod -aG GROUP NAME` adds a group.
> Without `-a`, `-G` replaces all their secondary groups with the ones
> you list: a classic way to lock someone out of something. `id NAME`
> shows the primary group and all the others.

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
Make the user `sarah` with no interactive shell, `/sbin/nologin`, and not in `sysadmins`. Accounts for services or for file ownership only should never get a login. Check it yourself: `getent passwd sarah` ends with `/sbin/nologin`, and `id sarah` shows no sysadmins.

> The last field of a line in /etc/passwd is the user's login shell.
> `useradd -s /sbin/nologin NAME` sets it when the user is made;
> `usermod -s` changes it later. A user with nologin can still own files
> and run services, but an attempt to log in prints a polite refusal and
> ends. `cat /etc/shells` lists the shells meant for logging in.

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
Make the user `alex` with the user ID (UID) `3456`. As with GIDs, a fixed UID keeps file ownership consistent across machines and NFS. Check it yourself: `id alex` shows `uid=3456`.

> `useradd -u UID NAME` sets the user's number; `usermod -u` changes it
> later (and renumbers the files in their home, but not elsewhere). UIDs
> below 1000 are for system accounts on RHEL; ordinary users start at
> 1000.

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
Give `natasha`, `harry`, `sarah` and `alex` each a password (any password). Until an account has one, nobody can log in to it with a password. Check it yourself: `grep -E '^(natasha|harry|sarah|alex):' /etc/shadow | cut -d: -f1,2` shows a field starting with `$` for each.

> `passwd NAME` asks for the new password twice. To set several without
> typing, `chpasswd` reads `name:password` lines from its input:
>
> ```
> echo 'natasha:Practice-2026' | chpasswd
> ```
>
> In /etc/shadow the second field is the hashed password: it starts with
> `$` when one is set; `!` or `!!` means none is set or the account is
> locked. `passwd -l` locks an account and `passwd -u` unlocks it.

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
