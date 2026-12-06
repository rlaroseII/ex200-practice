---
title: SELinux booleans
section: Security
learn: getsebool, setsebool -P, semanage boolean
lab: clean
---
# SELinux booleans

Booleans switch parts of the policy on and off without writing policy:
may the web server connect out, read users' home folders, send mail.

> `getsebool -a` lists them; `semanage boolean -l` adds what each one
> does. `setsebool NAME on` lasts until the next boot; `setsebool -P`
> writes it into the policy, which is what the exam wants.

## Find the right one
List the booleans about httpd with their descriptions: `semanage boolean -l | grep httpd`. Find the one that lets httpd scripts and modules connect to the network. Then `Enter`.

## Connections out, for good
Let httpd connect to the network, persistently.

```hint
`getsebool -a | grep httpd` lists Apache's booleans. setsebool changes one; one option makes it last across reboots.
```

```check
# why: httpd_can_network_connect is not on, or not set persistently (-P)
getsebool httpd_can_network_connect | grep -q -- '--> on$' &&
semanage boolean -l -C | grep -q '^httpd_can_network_connect '
```

```solution
setsebool -P httpd_can_network_connect on
```

## Users' web pages, for good
Let httpd read users' home folders (for `~user` pages), persistently.

```hint
Look for a boolean about home folders in the same list (`semanage boolean -l` describes each one).
```

```check
# why: the boolean for users' home folders is not on, or not set persistently (-P)
getsebool httpd_enable_homedirs | grep -q -- '--> on$' &&
semanage boolean -l -C | grep -q '^httpd_enable_homedirs '
```

```solution
setsebool -P httpd_enable_homedirs on
```

## After a reboot
Reboot server. Both should still be on.

```hint
`semanage boolean -l -C` lists only what was changed persistently.
```

```check rebooted
# why: server has not rebooted yet, or a boolean was not kept
getsebool httpd_can_network_connect | grep -q -- '--> on$' &&
getsebool httpd_enable_homedirs | grep -q -- '--> on$'
```

```solution
systemctl reboot
```
