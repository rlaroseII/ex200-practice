---
title: SELinux booleans
section: Security
learn: getsebool, setsebool -P, semanage boolean
lab: clean
---
# SELinux booleans

Booleans switch parts of the SELinux policy on and off without writing any
policy: may the web server make network connections, read users' home
folders, send mail. When a service is denied something it legitimately
needs, the fix is often a boolean rather than a label.

> `getsebool -a` lists every boolean with its value, and `semanage
> boolean -l` adds a description of each. `setsebool NAME on` lasts only
> until the next boot; `setsebool -P NAME on` writes it into the policy
> so it lasts, which is what the exam wants. Booleans are written NAME
> on or NAME off (1 and 0 work too).

## Find the right one
Search before you set: list the booleans about httpd with their descriptions, `semanage boolean -l | grep httpd`, and find the one that lets httpd scripts and modules connect to the network. The names are long but descriptive. Then press `Enter`.

> The list shows each boolean's current and default state, then its
> description in words. `grep -i network` on that list narrows it down.
> `sealert` often names the boolean to set in its advice, when a denial
> is one a boolean would allow.

## Connections out, for good
Let httpd connect to the network, persistently (it survives reboots). A web application that calls a database or an API on another machine needs this. Check it yourself: `getsebool httpd_can_network_connect` shows on.

> ```
> setsebool -P httpd_can_network_connect on
> ```
>
> `-P` takes a few seconds, because it rewrites the policy. Without it
> the change is lost at the next boot.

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
Let httpd read users' home folders, for `~user` web pages, persistently. Check it yourself: `getsebool httpd_enable_homedirs` shows on.

> The boolean is `httpd_enable_homedirs`: `setsebool -P
> httpd_enable_homedirs on`. Users' folders also need ordinary
> permissions that let Apache in (`chmod 711 ~user` and a readable
> `public_html`), but that is beyond this step.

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
Reboot server. Both booleans should still be on. Check it yourself: `getsebool httpd_can_network_connect httpd_enable_homedirs`.

> A boolean set without `-P` would show off again here.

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
