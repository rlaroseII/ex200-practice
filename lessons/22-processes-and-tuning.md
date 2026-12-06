---
title: Processes, priorities, tuning profiles
section: Running systems
learn: top and ps, kill and pkill, nice and renice, tuned-adm
lab: clean
---
# Processes, priorities, tuning profiles

server starts this lesson with two extra processes, one using all the CPU
it can get and a long batch job that should not compete with anything,
and the tuned profile `powersave`.

```setup
systemd-run --quiet --unit=lab-crunch bash -c 'exec -a cruncher sha1sum /dev/zero'
systemd-run --quiet --unit=lab-batch bash -c 'exec -a nightly-batch sleep infinity'
tuned-adm profile powersave >/dev/null 2>&1 || true
```

> `top` sorts by CPU (`M` by memory, `k` kills, `r` renices, `q`
> quits). `ps aux --sort=-%cpu | head` and `ps -eo pid,ni,comm,args`
> without the full screen. `kill PID` asks a process to stop (SIGTERM);
> `kill -9 PID` makes it. `pkill -f PATTERN` matches the command line.

## The CPU hog
Find the process using most of server's CPU and kill it.

```hint
`top` sorts by CPU (or `ps aux --sort=-%cpu`). kill takes a PID; pkill takes a name.
```

```check
# why: the process eating the CPU is still running
! pgrep -x sha1sum >/dev/null
```

```solution
pkill -x sha1sum
```

## A lower priority
Give the process `nightly-batch` (its command line starts with that name) a niceness of 10, without restarting it.

> Niceness runs from -20 (first) to 19 (last); 0 is the default. `renice
> -n 10 -p PID`; `nice -n 10 COMMAND` starts a command with one. Only root
> may lower a niceness.

```hint
`pgrep -f` finds a process by its command line; `renice` changes a running process's niceness.
```

```check
# why: nightly-batch is gone, or its niceness is not 10
p=$(pgrep -f '^nightly-batch' | head -n 1)
[ -n "$p" ] && [ "$(ps -o ni= -p "$p" | tr -d ' ')" = 10 ]
```

```solution
renice -n 10 -p "$(pgrep -f '^nightly-batch' | head -n 1)" >/dev/null
```

## A tuning profile
Make server use the tuned profile tuned recommends for it, now and after reboots.

> `tuned-adm list`, `tuned-adm recommend`, `tuned-adm profile NAME`,
> `tuned-adm active`. The choice is kept in /etc/tuned. tuned must be
> running and enabled for it to apply at boot.

```hint
`tuned-adm` lists, recommends, sets and shows profiles. tuned must be enabled for it to apply at boot.
```

```check
# why: the active tuned profile is not the recommended one, or tuned is not enabled
r=$(tuned-adm recommend 2>/dev/null)
[ -n "$r" ] && tuned-adm active 2>/dev/null | grep -q ": $r\$" && systemctl is-enabled -q tuned
```

```solution
tuned-adm profile "$(tuned-adm recommend)"
systemctl enable --now tuned
```
