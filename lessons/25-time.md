---
title: Time from infra
section: Maintaining systems
learn: chrony as a client, chronyc sources, timedatectl and time zones
lab: clean
---
# Time from infra

server takes its time from public NTP servers (the `pool` line in
`/etc/chrony.conf`). On the exam network there is one time source and the
task names it: here, infra.

## infra, and nothing else
Make chronyd on server use `infra.lab.example` as its only time source, and check that it does.

> Replace the `pool` (or `server`) lines in `/etc/chrony.conf` with
> `server infra.lab.example iburst`, then `systemctl restart chronyd`.
> `chronyc sources -v`: `^*` marks the source chronyd follows, `^?` one
> it cannot reach. `chronyc tracking` and `timedatectl` say whether the
> clock is synchronized.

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
Set server's time zone to `America/Chicago`.

> `timedatectl list-timezones | grep Chicago`, `timedatectl set-timezone
> America/Chicago`. It is the /etc/localtime link.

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
