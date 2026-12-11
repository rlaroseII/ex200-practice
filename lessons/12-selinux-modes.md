---
title: SELinux modes
section: Security
learn: getenforce, setenforce, /etc/selinux/config, a reboot
lab: clean
---
# SELinux modes

SELinux labels every file, process and port, and its policy says which
labels may touch which. It runs in one of three modes: enforcing (it
denies what the policy does not allow, and logs it), permissive (it only
logs what it would have denied) and disabled. Server starts this lesson in
permissive mode, now and at boot. The exam expects enforcing, and checks
it after a reboot, so both the running mode and the boot setting must be
right.

```setup
setenforce 0
sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
```

> `getenforce` shows the mode now and `sestatus` shows both the mode now
> and the mode from the configuration file. `setenforce 1` switches to
> enforcing now (`0` to permissive); it cannot switch SELinux on or off
> entirely. The `SELINUX=` line in `/etc/selinux/config` is the mode at
> boot. On RHEL 10, `SELINUX=disabled` in that file no longer turns
> SELinux off: only the kernel argument `selinux=0` does, and you should
> not do that on the exam.

## Enforcing now
Make SELinux enforcing, now. This changes the running system only. Check it yourself: `getenforce` prints Enforcing.

> `setenforce 1`. A system kept in permissive mode for a while may have
> files with wrong labels; those show up as denials once enforcing is
> on, which is what the SELinux lessons that follow are about.

```hint
`getenforce` says the mode; its partner changes it until the next boot.
```

```check
# why: SELinux is not enforcing now
[ "$(getenforce)" = Enforcing ]
```

```solution
setenforce 1
```

## Enforcing at boot
Make it enforcing at boot too, by setting the mode in SELinux's configuration file. Check it yourself: `sestatus` shows "Mode from config file: enforcing", or `grep ^SELINUX= /etc/selinux/config`.

> Edit `/etc/selinux/config` so its line reads `SELINUX=enforcing`. With
> sed, in one command:
>
> ```
> sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
> ```
>
> Leave the `SELINUXTYPE=targeted` line as it is.

```hint
The mode at boot is in a file under /etc/selinux. (A kernel argument can override it too: `grubby --info=ALL`.)
```

```check
# why: /etc/selinux/config does not say SELINUX=enforcing
grep -Eq '^SELINUX=enforcing[[:space:]]*$' /etc/selinux/config
```

```solution
sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
```

## After a reboot
Reboot server. It should come back in enforcing mode, from the configuration file. Check it yourself, after logging in again: `getenforce`.

> If the machine were switched from disabled to enforcing, it would need
> a full relabel at boot first (`touch /.autorelabel`); from permissive,
> the labels are already there.

```hint
Check that file once more, then reboot.
```

```check rebooted
# why: server has not rebooted yet, or it came back not enforcing (check the kernel arguments too)
[ "$(getenforce)" = Enforcing ] && ! grep -qw 'selinux=0' /proc/cmdline
```

```solution
systemctl reboot
```
