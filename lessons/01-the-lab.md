---
title: The lab, and how a lesson goes
section: Getting started
learn: a shell on server, root, a file checked by cnotes, a reboot
lab: clean
---
# The lab, and how a lesson goes

Everything in this course is done on server, the lab's machine, not on
this computer. Server is yours to break. Each step below is checked on it
every few seconds; do what it says and the box moves on.

## A shell on server
Press `$`: a shell on server opens beside this. Its prompt says `student@server`; if it says your own computer's name, you are in the wrong place. In it, `sudo -i` makes you root, as you will be on the exam. Then `touch /root/ready`.

> From a terminal of your own: `lab/ssh server` (or `lab/ssh infra`) in
> the course's folder.

> `$` runs ssh to the lesson's machine. `exit` (twice: root, then the
> shell) closes the pane; `$` again opens a new one.

```check
test -f /root/ready
```

```solution
touch /root/ready
```

## Words in a file
Put the line `server is mine` in `/root/ready` (`echo`, and `>`).

```check
grep -qx 'server is mine' /root/ready
```

```solution
echo 'server is mine' > /root/ready
```

## The documentation
The exam has no Internet, but every machine has its manuals. Find the man page that describes the format of `/etc/fstab` and put its section number (the number alone) in `/root/fstab-section`.

> `man -k fstab` (or `apropos`) lists pages whose descriptions match;
> `man 5 fstab` opens the one in section 5 (file formats), as `man 8
> mount` opens a command's. In a page, `/word` searches, `n` goes on, `q`
> quits. `info coreutils` is the GNU tools' longer manual, and
> `/usr/share/doc/PACKAGE` holds examples and notes: chrony's has a
> sample configuration.

```check
[ "$(tr -d '[:space:]' < /root/fstab-section 2>/dev/null)" = 5 ]
```

```solution
echo 5 > /root/fstab-section
```

## A reboot
Reboot server: `systemctl reboot`. The pane's ssh ends; once server is back (a minute or so), the check sees it, and that `/root/ready` is still there.

> The exam grades each machine after rebooting it. Every storage, network
> and service lesson ends with a reboot for that reason.

```check rebooted
grep -qx 'server is mine' /root/ready
```

```solution
systemctl reboot
```
