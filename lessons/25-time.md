---
title: Time from infra
section: Maintaining systems
learn: chrony as a client, chronyc sources, timedatectl and time zones
lab: clean
---
# Time from infra

Server takes its time from public NTP servers, through the `pool` line in
`/etc/chrony.conf`. Machines must agree on the time for logins,
certificates and logs to work, so on the exam network there is one time
source and the task names it: here, infra. chronyd is the service that
keeps the clock right.

## infra, and nothing else
Make chronyd on server use `infra.lab.example` as its only time source, and check that it is actually following it. Check it yourself: `chronyc sources` shows infra.lab.example marked `^*`, and no other sources.

> In `/etc/chrony.conf`, remove (or comment out with `#`) the `pool` and
> `server` lines, and add:
>
> ```
> server infra.lab.example iburst
> ```
>
> `iburst` makes the first synchronization quicker. Then `systemctl
> restart chronyd`. In `chronyc sources -v`, `^*` marks the source
> chronyd follows, `^+` a good one it could use, and `^?` one it cannot
> reach. `chronyc tracking` and `timedatectl` say whether the clock is
> synchronized. Allow a few seconds after the restart.

```hint
chrony's sources are the `server` and `pool` lines in `/etc/chrony.conf`. `chronyc sources` shows which one it follows (^*).
```

```check
# why: chrony.conf does not name infra as its only source, chronyd is not enabled, or it does not follow infra yet
[ "$(grep -Ec '^[[:space:]]*(server|pool)[[:space:]]' /etc/chrony.conf)" = 1 ] &&
grep -Eq '^[[:space:]]*server[[:space:]]+infra(\.lab\.example)?[[:space:]]' /etc/chrony.conf &&
systemctl is-enabled -q chronyd && chronyc -n sources 2>/dev/null | grep -q '^\^[*+].*192\.168\.150\.20'
```

```solution
sed -i 's/^\([[:space:]]*\)\(server\|pool\)[[:space:]]/#&/' /etc/chrony.conf
echo 'server infra.lab.example iburst' >> /etc/chrony.conf
systemctl enable chronyd
systemctl restart chronyd
for i in $(seq 30); do chronyc -n sources 2>/dev/null | grep -q '^\^[*+].*192\.168\.150\.20' && break; sleep 2; done
```

## A time zone
Set server's time zone to `America/Chicago`. The time zone changes how times are shown, not the clock itself, which stays in UTC. Check it yourself: `timedatectl` shows "Time zone: America/Chicago".

> `timedatectl list-timezones | grep Chicago` finds the exact name, then
> `timedatectl set-timezone America/Chicago`. It changes the link
> /etc/localtime. `tzselect` asks questions to find a zone's name if you
> do not know it.

```hint
`timedatectl list-timezones` and its set command.
```

```check
# why: the time zone is not America/Chicago
[ "$(timedatectl show -p Timezone --value 2>/dev/null)" = America/Chicago ]
```

```solution
timedatectl set-timezone America/Chicago
```
