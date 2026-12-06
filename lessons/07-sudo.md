---
title: Privileged access
section: Users and groups
learn: sudo for a group, a file in /etc/sudoers.d, visudo
lab: clean
---
# Privileged access

Who may run what as root lives in /etc/sudoers and the files in
/etc/sudoers.d. A mistake there can lock everyone out of sudo:
`visudo` checks before it saves.

## A group and a user
Make the group `admins`, and the user `ops` in it (a secondary group).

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
Members of `admins` may run any command as root with sudo, without a password. Put the rule in its own file in `/etc/sudoers.d/`.

> `visudo -f /etc/sudoers.d/admins`, with the line
> `%admins ALL=(ALL) NOPASSWD: ALL`. `%` means a group.
> `visudo -c` checks every file.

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
Check it as ops would: `runuser -u ops -- sudo -n whoami` prints `root`. Then `Enter`.

> `sudo -n` never asks for a password: it fails instead, which is what a
> script wants.

## A user who may run one thing
Let the user `harold` (make him) run only `/usr/bin/systemctl restart chronyd` as root, with sudo, with his password. Put the rule in `/etc/sudoers.d/harold`.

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
