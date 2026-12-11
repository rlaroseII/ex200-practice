---
title: The boot loader, and getting in without a password
section: Running systems
learn: grubby, /etc/default/grub and grub2-mkconfig, rd.break, resetting root's password, autorelabel
lab: clean
---
# The boot loader, and getting in without a password

The exam may give you a machine whose root password nobody knows. Getting
in is then the first task, and nothing else on that machine can be done
until it is. You get in by stopping the boot in GRUB, the boot loader,
from the machine's own screen: here that is `lab/console server`, in a
terminal on this computer (Ctrl-] leaves it). server shows the GRUB menu
for 5 seconds. Before that, two everyday boot settings: an argument for
the kernel, and how long GRUB waits.

```setup
echo "root:$(head -c 24 /dev/urandom | base64)" | chpasswd
```

> Kernel arguments: `grubby --update-kernel=ALL --args="ARG"` adds one
> to every boot entry (`--remove-args` takes one away), and `grubby
> --info=DEFAULT` shows the default entry's. GRUB's own settings, such
> as its timeout, are in `/etc/default/grub`, and `grub2-mkconfig -o
> /boot/grub2/grub.cfg` applies them.

## A kernel argument
Make every boot entry start the kernel with the argument `audit_backlog_limit=8192`. Kernel arguments tune the kernel from the start of the boot; this one gives the audit system a bigger queue. It takes effect at the next boot. Check it yourself: `grubby --info=ALL | grep args` shows it on every entry.

> ```
> grubby --update-kernel=ALL --args="audit_backlog_limit=8192"
> ```
>
> `ALL` covers every installed kernel, and new kernels installed later
> inherit the arguments too. `cat /proc/cmdline` shows the arguments of
> the kernel running now, which will include it after the reboot.

```hint
`grubby` changes boot entries; `grubby --info=ALL` shows each one's args. It can change all entries at once.
```

```check
# why: not every boot entry has audit_backlog_limit=8192
grubby --info=ALL 2>/dev/null | grep '^args=' | grep -vq 'audit_backlog_limit=8192' && exit 1
grubby --info=DEFAULT 2>/dev/null | grep -q 'audit_backlog_limit=8192'
```

```solution
grubby --update-kernel=ALL --args=audit_backlog_limit=8192
```

## A longer menu
Make GRUB wait 10 seconds before it boots the default entry. A longer wait gives you time to interrupt a boot on a slow console. Check it yourself: `grep TIMEOUT /etc/default/grub` and `grep timeout /boot/grub2/grub.cfg` both show 10.

> Set `GRUB_TIMEOUT=10` in `/etc/default/grub`, then rebuild GRUB's
> configuration so it takes effect:
>
> ```
> grub2-mkconfig -o /boot/grub2/grub.cfg
> ```
>
> Editing the file alone changes nothing: GRUB reads grub.cfg, which
> grub2-mkconfig writes from it.

```hint
GRUB's own settings are in `/etc/default/grub`; they take effect when grub.cfg is made again from it.
```

```check
# why: GRUB_TIMEOUT is not 10, or grub.cfg was not made again from it
grep -Eq '^GRUB_TIMEOUT=10$' /etc/default/grub && grep -Eq 'set timeout=10$' /boot/grub2/grub.cfg
```

```solution
sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=10/' /etc/default/grub
grub2-mkconfig -o /boot/grub2/grub.cfg >/dev/null 2>&1
```

## Root's password, from the console
Nobody knows root's password now. From server's console, interrupt its boot and set root's password to `Recovered-2026`. (sudo from your ssh session would work in this lab, but not on the exam: do it the exam's way.) After this reboot the kernel argument from the first step is in force too, and the check looks for both. Follow the steps in the lesson's note beside the box.

> In a terminal on this computer, `lab/console server`, and log in as
> student (password: student). Reboot (`sudo systemctl reboot`) and
> watch for the GRUB menu: press `e` on the first entry. Find the line
> starting `linux`, go to its end (Ctrl-e), add `rd.break`, and press
> Ctrl-x to boot with it. The boot stops early, at a `switch_root:/#`
> prompt, with the real system mounted read-only at /sysroot:
>
> ```
> mount -o remount,rw /sysroot
> chroot /sysroot
> passwd root
> touch /.autorelabel
> exit
> exit
> ```
>
> The relabel matters: `passwd` wrote /etc/shadow without its SELinux
> label, and without the relabel nobody could log in. It takes a minute,
> then the machine starts again by itself.
>
> On RHEL 10, `init=/bin/bash` in place of `rd.break` works too: then
> `mount -o remount,rw /`, `passwd`, `touch /.autorelabel`, and `exec
> /sbin/init`.

```hint
At the GRUB menu, `e` edits an entry; an argument on the `linux` line stops the boot in the initramfs. The real system is mounted read-only under /sysroot. SELinux labels need fixing after.
```

```check rebooted
# why: server has not rebooted yet, or root's password, /etc/shadow's label or the kernel argument is not right
h=$(getent shadow root | cut -d: -f2)
python3 -W ignore -c 'import crypt, sys; sys.exit(crypt.crypt("Recovered-2026", sys.argv[1]) != sys.argv[1])' "$h" &&
ls -Z /etc/shadow | grep -q shadow_t &&
grep -qw 'audit_backlog_limit=8192' /proc/cmdline
```

```solution
echo 'root:Recovered-2026' | chpasswd
systemctl reboot
```
