---
title: Processes, priorities, tuning profiles
section: Running systems
learn: top and ps, kill and pkill, nice and renice, tuned-adm
lab: clean
---
# Processes, priorities, tuning profiles

Server starts this lesson with two extra processes: one using all the CPU
it can get, and a long batch job that should not compete with anything
else. Its tuned profile is set to `powersave`. You will find and stop the
first, lower the priority of the second without stopping it, and give
server the tuning profile meant for it.

```setup
systemd-run --quiet --unit=lab-crunch bash -c 'exec -a cruncher sha1sum /dev/zero'
systemd-run --quiet --unit=lab-batch bash -c 'exec -a nightly-batch sleep infinity'
tuned-adm profile powersave >/dev/null 2>&1 || true
```

> `top` shows processes sorted by CPU use (`M` sorts by memory, `k`
> kills, `r` renices, `q` quits). Without the full screen: `ps aux
> --sort=-%cpu | head` and `ps -eo pid,ni,comm,args`. `kill PID` asks a
> process to stop (SIGTERM, which it may handle); `kill -9 PID` forces
> it (SIGKILL). `pkill -f PATTERN` and `pgrep -f PATTERN` match against
> the whole command line.

## The CPU hog
Find the process using most of server's CPU, and kill it. Before killing anything on a real machine, check what it is: its command line and its owner. Check it yourself: `top` no longer shows a process at around 100% CPU.

> `top` puts it at the top; its first column is the PID. Or:
>
> ```
> ps aux --sort=-%cpu | head -3
> ```
>
> Then `kill PID`, and if it is still there a few seconds later, `kill
> -9 PID`.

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
Give the running process `nightly-batch` (its command line starts with that name) a niceness of 10, without restarting it. A higher niceness means it yields the CPU to everything else, while still finishing its work. Check it yourself: `ps -eo pid,ni,args | grep nightly` shows NI 10.

> Niceness runs from -20 (most favoured) to 19 (least); 0 is the
> default. `renice -n 10 -p PID` changes a running process's; `nice -n
> 10 COMMAND` starts a command with one. Only root may lower a niceness
> (give more priority). `pgrep -f '^nightly-batch'` finds the PID by its
> command line.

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
Make server use the tuned profile that tuned recommends for it, now and after reboots. tuned adjusts kernel settings for a machine's role; a virtual machine has its own profile. Check it yourself: `tuned-adm active` shows the same profile as `tuned-adm recommend`.

> ```
> tuned-adm recommend
> tuned-adm profile NAME
> tuned-adm active
> ```
>
> `tuned-adm list` shows them all. The choice is saved in /etc/tuned and
> applied at boot, but only if the tuned service itself is running and
> enabled: `systemctl enable --now tuned`.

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
