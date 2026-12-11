---
title: Logs and the journal
section: Running systems
learn: journalctl filters, /var/log, keeping the journal across reboots
lab: clean
---
# Logs and the journal

systemd's journal collects what every service, the kernel and programs
using `logger` write, with the time, the unit and the priority of each
message. Unless `/var/log/journal` exists, or journald is set to
`Storage=persistent`, the journal is kept in /run, in memory, and is lost
at every reboot. Some services also write their own files in /var/log. On
the exam you search the journal to find something, and make it persistent.

```setup
rm -rf /var/log/journal
mkdir -p /etc/systemd/journald.conf.d /var/lib/lab
printf '[Journal]\nStorage=auto\n' > /etc/systemd/journald.conf.d/00-lab.conf
systemctl restart systemd-journald
code=$((RANDOM % 9000 + 1000))
echo "$code" > /var/lib/lab/door-code
logger -t lab-door -p auth.warning "the door code is now $code"
```

> `journalctl -u sshd` shows one unit's messages; `-p err` that priority
> and worse; `-b` this boot (`-b -1` the one before); `--since "10 min
> ago"` a time window; `-f` follows new messages as they come; `-t TAG`
> what was logged with that tag (logger's `-t`); `-o verbose` every
> field. `journalctl --list-boots` lists the boots the journal holds.

## Find it in the journal
A program tagged `lab-door` has logged a door code on server. Find it in the journal and put the code, the number alone, into `/root/door-code`. Searching by tag, unit or time is quicker than scrolling through everything. Check it yourself: `cat /root/door-code` shows only the number.

> `journalctl -t lab-door` shows only that tag's messages. To keep just
> the number, look at the message, then write it with `echo`; or cut it
> out with `grep -o '[0-9]\+'`. `journalctl` pages its output with
> `less`; `--no-pager` prints it all at once, for pipes.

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
Make the journal persistent, so it is kept across reboots. Without it, the messages from before a crash are gone after the reboot, which is exactly when you need them. Check it yourself: `ls /var/log/journal` shows a folder named by the machine ID.

> Two ways. Make the folder, and journald uses it from its next start:
>
> ```
> mkdir -p /var/log/journal
> systemctl restart systemd-journald
> ```
>
> (`journalctl --flush` moves what is in /run there.) Or set it
> explicitly, in a file of your own in `/etc/systemd/journald.conf.d/`
> ending in `.conf`:
>
> ```
> [Journal]
> Storage=persistent
> ```
>
> then restart systemd-journald. Files in that folder are read after
> journald.conf and win over it.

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
Reboot server. When it is back, the journal should still have the boot before this one. Check it yourself: `journalctl --list-boots` lists at least two boots, and `journalctl -b -1` shows the previous one.

> With a volatile journal, `--list-boots` would show only the current
> boot.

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
