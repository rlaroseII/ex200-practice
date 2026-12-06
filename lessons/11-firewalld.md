---
title: The firewall
section: Security
learn: firewall-cmd, services and ports, runtime and permanent, zones
lab: clean
---
# The firewall

firewalld keeps two sets of rules: the runtime ones, in force now, and the
permanent ones, loaded at boot. A rule in only one of them is half a rule.

> `firewall-cmd --list-all` shows the default zone's runtime rules,
> `--permanent --list-all` the saved ones. `--runtime-to-permanent`
> saves what is in force now; `--reload` throws away runtime changes
> that were not saved.

## Is it on?
Check that firewalld is running and starts at boot: `systemctl status firewalld`, `firewall-cmd --state`, `firewall-cmd --get-default-zone`. Then `Enter`.

## A service, now and for good
Allow the `http` service in the default zone, now and permanently.

> `firewall-cmd --add-service=http` (now), then the same with
> `--permanent` (at boot). Or `--permanent` first, then `--reload`.
> `firewall-cmd --get-services` lists the names it knows.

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
Allow TCP port `8443` in the default zone, now and permanently.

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
Make sure the `cockpit` service is not allowed in the default zone, now or at boot (remove it if it is).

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
Reboot server. http and 8443/tcp should still be allowed, and firewalld running.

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
