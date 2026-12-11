---
title: Privileged access
section: Users and groups
learn: sudo for a group, a file in /etc/sudoers.d, visudo
lab: clean
---
# Privileged access

sudo lets chosen users run chosen commands as root, and logs each use. Who
may run what is written in `/etc/sudoers` and in the files of
`/etc/sudoers.d/`, which it includes. A syntax error there can lock
everyone out of sudo, so always edit with `visudo`: it checks the file
before saving and refuses to save a broken one.

## A group and a user
Make the group `admins`, and the user `ops` with `admins` as a secondary group. Giving sudo rights to a group, rather than to each user, means adding a person later is one `usermod`. Check it yourself: `id ops` lists admins.

> `groupadd admins`, then `useradd -G admins ops`. The same commands as
> in the Users and groups lesson; here they set up who the next rule is
> for.

```hint
`groupadd`, then `useradd` with the option for a secondary group.
```

```check
# why: ops is missing, or not in the group admins
id -nG ops | tr ' ' '\n' | grep -qx admins
```

```solution
groupadd admins
useradd -G admins ops
```

## Sudo for the group
Let every member of `admins` run any command as root with sudo, without being asked for a password. Put the rule in a file of its own in `/etc/sudoers.d/`, which keeps your changes apart from the distribution's sudoers. Check it yourself: `visudo -c` says every file parses OK.

> A sudoers rule reads WHO WHERE=(AS WHOM) WHAT. `%` before a name means
> a group:
>
> ```
> %admins ALL=(ALL) NOPASSWD: ALL
> ```
>
> "Members of admins, on any host, as any user, without a password, any
> command." Write it with `visudo -f /etc/sudoers.d/admins`, which
> checks the syntax when you save. The file must not be writable by
> others, and files whose names contain a `.` or end in `~` are skipped.
> `visudo -c` checks every file at once.

```hint
A sudoers rule starts with who: a group's name has a % in front. NOPASSWD: goes before the commands. `visudo -cf FILE` checks a file.
```

```check
# why: no valid rule in /etc/sudoers.d gives %admins every command without a password
visudo -c -q &&
grep -rqsE '^[[:space:]]*%admins[[:space:]]' /etc/sudoers.d/ &&
sudo -l -U ops | grep -qE 'NOPASSWD: *ALL'
```

```solution
echo '%admins ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/admins
chmod 440 /etc/sudoers.d/admins
```

## As ops
Check the rule as ops would use it: `runuser -u ops -- sudo -n whoami` should print `root`. Testing a rule as the user it is for catches mistakes that `visudo -c` cannot, such as the wrong group name. Then press `Enter`.

> `runuser -u USER -- COMMAND` runs a command as another user (root
> only), without asking for their password. `sudo -n` (non-interactive)
> never asks for a password: if one would be needed it fails instead,
> which is what you want in a test or a script. `sudo -l -U ops` lists
> what ops may run.

## A user who may run one thing
Make the user `harold` and let him run exactly `/usr/bin/systemctl restart chronyd` as root with sudo, asked for his own password, and nothing else. Put the rule in `/etc/sudoers.d/harold`. Narrow rules like this are how help desks get just enough power. Check it yourself: `sudo -l -U harold` lists that one command.

> Name the command by its full path, with its arguments: only that exact
> command line is allowed.
>
> ```
> harold ALL=(root) /usr/bin/systemctl restart chronyd
> ```
>
> Without `NOPASSWD:` sudo asks harold for his own password (not
> root's), so give him one (`passwd harold`). `which systemctl` shows
> the path to use; a rule naming a path that does not exist never
> matches.

```hint
A rule can end with a full path and its arguments instead of ALL. `sudo -l -U harold` shows what he may run.
```

```check
# why: harold cannot run that one command with sudo, or he may run more than it, or sudoers does not parse
visudo -c -q &&
sudo -l -U harold | grep -q '/usr/bin/systemctl restart chronyd' &&
! sudo -l -U harold | grep -qE '\(ALL( : ALL)?\) (NOPASSWD: )?ALL$'
```

```solution
useradd harold
echo 'harold ALL=(root) /usr/bin/systemctl restart chronyd' > /etc/sudoers.d/harold
chmod 440 /etc/sudoers.d/harold
```
