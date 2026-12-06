---
title: SELinux modes
section: Security
learn: getenforce, setenforce, /etc/selinux/config, a reboot
lab: clean
---
# SELinux modes

Server starts this lesson with SELinux permissive, now and at boot.
Permissive logs what it would have denied, and denies nothing. The exam
expects enforcing, and checks it after a reboot.

```setup
setenforce 0
sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
```

> `setenforce 1` changes the mode now; `/etc/selinux/config`'s
> `SELINUX=` line is the mode at boot. On RHEL 10 `SELINUX=disabled` in
> that file no longer turns SELinux off: only the kernel argument
> `selinux=0` does (`grubby --update-kernel ALL --args selinux=0`), and
> you should not on the exam. `sestatus` shows both modes at once.

## Enforcing now
Make SELinux enforcing, now.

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
Make it enforcing at boot too.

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
Reboot server. It should come back enforcing.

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
