---
title: The boot loader, and getting in without a password
section: Running systems
learn: grubby, /etc/default/grub and grub2-mkconfig, rd.break, resetting root's password, autorelabel
lab: clean
---
# The boot loader, and getting in without a password

The exam may hand you a machine whose root password nobody knows: getting
in is the first task, and nothing else on that machine can be done until
it is. For that you stop the boot in GRUB, from the machine's own screen:
here `lab/console server`, in a terminal on this computer (Ctrl-] leaves
it). server shows GRUB there for 5 seconds.

```setup
echo "root:$(head -c 24 /dev/urandom | base64)" | chpasswd
```

> Kernel arguments: `grubby --update-kernel=ALL --args="ARG"` (and
> `--remove-args`); `grubby --info=DEFAULT` shows them. GRUB's own
> settings, such as its timeout: `/etc/default/grub`, then
> `grub2-mkconfig -o /boot/grub2/grub.cfg` to apply them.

## A kernel argument
Make every boot entry start the kernel with `audit_backlog_limit=8192`.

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
Make GRUB wait 10 seconds before it boots the default entry.

> Set `GRUB_TIMEOUT=10` in `/etc/default/grub` and run grub2-mkconfig:
> the file alone changes nothing.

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
Nobody knows root's password now. From server's console, interrupt its boot and set root's password to `Recovered-2026`. (sudo from your ssh session would work here, but not on the exam: do it the exam's way.) After this reboot the kernel argument from the first step is in force too: the check looks for both.

> In `lab/console server`, reboot (`systemctl reboot` as student, with
> sudo), and at the GRUB menu press `e` on the first entry. On the
> line starting `linux`, add `rd.break` at the end, and Ctrl-x. At the
> `switch_root:/#` prompt:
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
> The relabel (SELinux contexts, `/etc/shadow`'s above all: passwd wrote
> it without one) takes a minute, then the machine starts again. Without
> it, nobody can log in. On RHEL 10 `init=/bin/bash` works too: then
> `mount -o remount,rw /`, `passwd`, `touch /.autorelabel`, `exec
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
