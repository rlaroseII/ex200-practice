---
title: The firewall
section: Security
learn: firewall-cmd, services and ports, runtime and permanent, zones
lab: clean
---
# The firewall

firewalld decides which traffic may reach server. It keeps two sets of
rules: the runtime rules, in force right now, and the permanent rules,
which are saved and loaded at boot. A rule added to only one of them is
half a rule: runtime only, and it is gone at the next boot; permanent
only, and it does nothing until the next reload. Rules belong to zones;
server's card is in the default zone, so that is where the tasks go.

> `firewall-cmd --list-all` shows the default zone's runtime rules, and
> `firewall-cmd --permanent --list-all` the saved ones: compare them.
> `--runtime-to-permanent` saves everything in force now, and `--reload`
> loads the permanent rules, throwing away runtime changes that were not
> saved.

## Is it on?
First, make sure the firewall is running at all and will start at boot; there is no point adding rules to a stopped firewall. Run `systemctl status firewalld` (look for "enabled" and "active (running)"), `firewall-cmd --state` and `firewall-cmd --get-default-zone`. Then press `Enter`.

> If firewalld were stopped or disabled: `systemctl enable --now
> firewalld`. The default zone on RHEL is `public`. `firewall-cmd
> --get-active-zones` shows which cards are in which zone.

## A service, now and for good
Allow the `http` service in the default zone, both now and permanently. A service name stands for its ports (http is TCP 80), which keeps the rules readable. Check it yourself: http appears in both `firewall-cmd --list-services` and `firewall-cmd --permanent --list-services`.

> Add it twice, once for now and once for boot:
>
> ```
> firewall-cmd --add-service=http
> firewall-cmd --permanent --add-service=http
> ```
>
> Or add it with `--permanent` only and then `firewall-cmd --reload`.
> `firewall-cmd --get-services` lists every service name firewalld
> knows, and `firewall-cmd --info-service=http` shows its ports.

```hint
firewall-cmd changes the runtime rules unless told `--permanent`; one command copies the permanent ones into force (or do both).
```

```check
# why: http is not allowed both now and in the permanent rules
firewall-cmd -q --query-service=http && firewall-cmd -q --permanent --query-service=http
```

```solution
firewall-cmd -q --permanent --add-service=http
firewall-cmd -q --reload
```

## A port
Allow TCP port `8443` in the default zone, now and permanently. When no service name fits, open the port itself, with its protocol. Check it yourself: `firewall-cmd --list-ports` and `firewall-cmd --permanent --list-ports` both show 8443/tcp.

> Ports are written PORT/PROTOCOL, and a range as `8000-8100/tcp`:
>
> ```
> firewall-cmd --add-port=8443/tcp
> firewall-cmd --permanent --add-port=8443/tcp
> ```

```hint
Ports are written NUMBER/PROTOCOL. The same two sets of rules as for services.
```

```check
# why: 8443/tcp is not allowed both now and in the permanent rules
firewall-cmd -q --query-port=8443/tcp && firewall-cmd -q --permanent --query-port=8443/tcp
```

```solution
firewall-cmd -q --permanent --add-port=8443/tcp
firewall-cmd -q --reload
```

## One that should not be there
Make sure the `cockpit` service is not allowed in the default zone, now or at boot, removing it if it is. Tasks sometimes ask you to close something; check both sets of rules, because it may be in one and not the other. Check it yourself: cockpit is in neither `--list-services` nor `--permanent --list-services`.

> `--remove-service=cockpit`, with and without `--permanent`. Removing
> something that is not there gives a warning, not an error, so it is
> safe to run both.

```hint
`firewall-cmd --list-all` shows what is allowed; removing is the add command's twin. Both sets again.
```

```check
# why: cockpit is still allowed, now or in the permanent rules
! firewall-cmd -q --query-service=cockpit && ! firewall-cmd -q --permanent --query-service=cockpit
```

```solution
firewall-cmd -q --permanent --remove-service=cockpit || true
firewall-cmd -q --reload
```

## After a reboot
Reboot server. http and 8443/tcp should still be allowed, and firewalld running. This is where a runtime-only rule would show itself. Check it yourself: `firewall-cmd --list-all`.

> After a boot the runtime rules are a fresh copy of the permanent ones,
> so whatever `--list-all` shows now is what you saved.

```hint
What is permanent survives a reboot. `firewall-cmd --permanent --list-all` shows it.
```

```check rebooted
# why: server has not rebooted yet, firewalld is not running and enabled, or http or 8443/tcp is gone
systemctl is-active -q firewalld && systemctl is-enabled -q firewalld &&
firewall-cmd -q --query-service=http && firewall-cmd -q --query-port=8443/tcp
```

```solution
systemctl reboot
```
