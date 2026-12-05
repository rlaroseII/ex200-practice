---
title: Targets and services
section: Running systems
learn: systemctl get-default and set-default, isolate, enable and disable, start and stop, reboot and poweroff
lab: clean
---
# Targets and services

A target is a set of units systemd brings up together: `multi-user.target`
is a server with networking and no desktop, `graphical.target` adds the
desktop, `rescue.target` is a single root shell with local file systems,
`emergency.target` even less. server starts this lesson set to boot into
graphical.target, with atd stopped and turned off.

```setup
systemctl set-default graphical.target >/dev/null 2>&1
systemctl disable --now atd >/dev/null 2>&1
```

> Now: `systemctl isolate multi-user.target` (or rescue.target) switches
> targets on a running system. At boot: in GRUB, `e` on an entry, add
> `systemd.unit=rescue.target` to the `linux` line, Ctrl-x. For good:
> `systemctl set-default`. `systemctl reboot` and `systemctl poweroff`
> (or `shutdown -r now`) stop services in order first.

## The default target
Make server boot into `multi-user.target` from now on.

```check
[ "$(systemctl get-default)" = multi-user.target ]
```

```solution
systemctl set-default multi-user.target
```

## A service, now and at boot
Start `atd` now, and make it start at every boot.

> `systemctl enable --now atd`. `systemctl status atd` shows both: the
> "Loaded" line says enabled or disabled, "Active" running or not.
> `systemctl is-enabled` and `is-active` say it in one word, for scripts.

```check
systemctl is-active -q atd && [ "$(systemctl is-enabled atd)" = enabled ]
```

```solution
systemctl enable --now atd
```

## A service that must not start
Make sure nothing can start `kdump` (on server it is not needed): stopped, and masked so that even another unit cannot start it.

> `systemctl mask` links the unit to /dev/null: `disable` only removes
> the boot-time link, and anything that wants the unit still starts it.
> `unmask` undoes it.

```check
[ "$(systemctl is-enabled kdump 2>/dev/null)" = masked ] && ! systemctl is-active -q kdump
```

```solution
systemctl disable --now kdump >/dev/null 2>&1 || true
systemctl mask kdump
```

## After a reboot
Reboot server. When it is back: multi-user.target, atd running.

```check rebooted
[ "$(systemctl get-default)" = multi-user.target ] && systemctl is-active -q atd &&
systemctl is-active -q multi-user.target && ! systemctl is-active -q graphical.target
```

```solution
systemctl reboot
```
