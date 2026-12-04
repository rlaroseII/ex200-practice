---
title: The lab, and how a lesson goes
section: Getting started
learn: a shell on server, root, a file checked by cnotes, a reboot
lab: clean
---
# The lab, and how a lesson goes

Server is yours to break. Each step below is checked on it every few
seconds; do what it says and the box moves on.

## A shell on server
Press `$`: a shell on server opens beside this. In it, `sudo -i` makes you root, as you will be on the exam. Then `touch /root/ready`.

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
