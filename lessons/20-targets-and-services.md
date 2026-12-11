---
title: Targets and services
section: Running systems
learn: systemctl get-default and set-default, isolate, enable and disable, start and stop, reboot and poweroff
lab: clean
---
# Targets and services

systemd starts everything on a RHEL machine, as units: services, mounts,
timers. A target is a set of units brought up together, and the default
target decides what the machine boots into: `multi-user.target` is a
server with networking and no desktop, `graphical.target` adds the
desktop, `rescue.target` is a single root shell with local file systems
mounted, and `emergency.target` even less. Server starts this lesson set
to boot into graphical.target, with atd stopped and turned off.

```setup
systemctl set-default graphical.target >/dev/null 2>&1
systemctl disable --now atd >/dev/null 2>&1
```

> To switch now: `systemctl isolate multi-user.target` (or
> rescue.target) on a running system. For one boot only: in GRUB, `e` on
> an entry, add `systemd.unit=rescue.target` to the end of the `linux`
> line, then Ctrl-x. For good: `systemctl set-default`. `systemctl
> reboot` and `systemctl poweroff` (or `shutdown -r now`) stop services
> in order first.

## The default target
Make server boot into `multi-user.target` from now on. A server has no use for a desktop, and the exam may ask for either. Check it yourself: `systemctl get-default` prints multi-user.target.

> `systemctl set-default multi-user.target`. It changes the link
> `/etc/systemd/system/default.target`. It does not switch targets now;
> `systemctl isolate multi-user.target` would, but the reboot at the end
> of this lesson will do it.

```hint
`systemctl get-default` says it; its partner sets it.
```

```check
# why: the default target is not multi-user.target
[ "$(systemctl get-default)" = multi-user.target ]
```

```solution
systemctl set-default multi-user.target
```

## A service, now and at boot
Start the service `atd` now, and make it start at every boot. "Started" and "enabled" are separate: a service can be running but not start at the next boot, or the other way round. Check it yourself: `systemctl is-active atd` and `systemctl is-enabled atd` print active and enabled.

> `systemctl start` starts a service now and `systemctl enable` makes it
> start at boot; `systemctl enable --now atd` does both. `systemctl
> status atd` shows both at once: the "Loaded" line says enabled or
> disabled, and "Active" says running or not. `is-enabled` and
> `is-active` say it in one word, for scripts.

```hint
systemctl can start a service and enable it in one command.
```

```check
# why: atd is not both running and enabled
systemctl is-active -q atd && [ "$(systemctl is-enabled atd)" = enabled ]
```

```solution
systemctl enable --now atd
```

## A service that must not start
Make sure nothing can start `kdump` (server does not need it): stop it, and mask it so that not even another unit can start it. Disabling is not enough, because a disabled service still starts when something else asks for it. Check it yourself: `systemctl is-enabled kdump` prints masked, and `is-active` prints inactive.

> `systemctl mask --now kdump` stops it and masks it in one go. Masking
> links the unit to /dev/null, so every attempt to start it fails, by
> hand or by another unit. `disable` only removes the link that starts
> it at boot. `systemctl unmask kdump` undoes a mask.

```hint
disable only removes it from boot; another systemctl verb stops anything at all from starting it.
```

```check
# why: kdump is not masked, or it is running
[ "$(systemctl is-enabled kdump 2>/dev/null)" = masked ] && ! systemctl is-active -q kdump
```

```solution
systemctl disable --now kdump >/dev/null 2>&1 || true
systemctl mask kdump
```

## After a reboot
Reboot server. When it is back, it should be in multi-user.target, with atd running and kdump not. Check it yourself: `systemctl get-default`, `systemctl is-active atd kdump`.

> `systemctl list-units --type=service --state=failed` lists any service
> that failed to start at boot: a good first look after every reboot on
> the exam.

```hint
Check `systemctl get-default` and `systemctl is-enabled atd`, then reboot.
```

```check rebooted
# why: server has not rebooted yet, or it came back in the wrong target or without atd
[ "$(systemctl get-default)" = multi-user.target ] && systemctl is-active -q atd &&
systemctl is-active -q multi-user.target && ! systemctl is-active -q graphical.target
```

```solution
systemctl reboot
```
