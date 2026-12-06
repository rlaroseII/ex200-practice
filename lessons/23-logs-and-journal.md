---
title: Logs and the journal
section: Running systems
learn: journalctl filters, /var/log, keeping the journal across reboots
lab: clean
---
# Logs and the journal

systemd's journal collects what every service, the kernel and `logger`
write. Unless `/var/log/journal` exists (or journald is told
`Storage=persistent`), it lives in /run and is gone at each reboot. Some
services also write files in /var/log.

```setup
rm -rf /var/log/journal
mkdir -p /etc/systemd/journald.conf.d /var/lib/lab
printf '[Journal]\nStorage=auto\n' > /etc/systemd/journald.conf.d/00-lab.conf
systemctl restart systemd-journald
code=$((RANDOM % 9000 + 1000))
echo "$code" > /var/lib/lab/door-code
logger -t lab-door -p auth.warning "the door code is now $code"
```

> `journalctl -u sshd` (a unit), `-p err` (that priority and worse), `-b`
> (this boot; `-b -1` the one before), `--since "10 min ago"`, `-f`
> (follow), `-t TAG` (what was logged with that tag), `-o verbose` (every
> field). `journalctl --list-boots` lists the boots it has.

## Find it in the journal
A program tagged `lab-door` logged a door code on server. Put the code, the number alone, in `/root/door-code`.

```hint
journalctl can filter by the tag (identifier) a program logged with. `-o cat` shows the messages alone.
```

```check
# why: /root/door-code does not hold the code that was logged
[ "$(tr -d '[:space:]' < /root/door-code 2>/dev/null)" = "$(cat /var/lib/lab/door-code)" ]
```

```solution
journalctl -t lab-door -o cat | grep -o '[0-9]*$' | tail -n 1 > /root/door-code
```

## Keep the journal
Make the journal kept across reboots.

> `mkdir /var/log/journal` and restart (or `journalctl --flush`)
> systemd-journald; or `Storage=persistent` in a file in
> `/etc/systemd/journald.conf.d/`. Files there are read after
> journald.conf and win.

```hint
journald keeps the journal on disk if a certain folder exists, or if its config says Storage=persistent.
```

```check
# why: the journal is not being written to /var/log/journal
[ -d /var/log/journal ] && [ -n "$(find /var/log/journal -name '*.journal' 2>/dev/null | head -n 1)" ]
```

```solution
mkdir -p /var/log/journal
systemctl restart systemd-journald
journalctl --flush
```

## After a reboot
Reboot server. When it is back, the journal should still have the boot before it.

```hint
`journalctl --list-boots` will list two boots once the journal is kept.
```

```check rebooted
# why: server has not rebooted yet, or the journal did not keep the boot before
[ "$(journalctl --list-boots 2>/dev/null | grep -cE '[0-9a-f]{32}')" -ge 2 ]
```

```solution
systemctl reboot
```
