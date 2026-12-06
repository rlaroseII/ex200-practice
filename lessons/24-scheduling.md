---
title: at, cron and timers
section: Maintaining systems
learn: at and atq, crontab -e -u, the five fields, a systemd timer and its service
lab: clean
---
# at, cron and timers

Three ways to run something later: `at` once, cron on a schedule, and a
systemd timer on a schedule with a service's logging, dependencies and
`systemctl list-timers`.

## Once, tonight
Make an at job that runs `date > /root/at-ran` at 23:45 today.

> `at 23:45`, the command, Ctrl-d. `atq` lists jobs, `at -c N` shows one
> (its command at the end), `atrm N` removes it. `echo CMD | at TIME`
> does it in one line. atd must be running.

```hint
`at TIME` reads the commands to run from its input; `atq` lists jobs and `at -c N` shows one.
```

```check
# why: there is no at job at 23:45 that runs date > /root/at-ran
for j in $(atq | awk '{ print $1 }'); do
    atq | awk -v j="$j" '$1 == j' | grep -q ' 23:45:00 ' && at -c "$j" | grep -q 'date > /root/at-ran' && exit 0
done
exit 1
```

```solution
echo 'date > /root/at-ran' | at 23:45 2>/dev/null
```

## A cron job for a user
As the user `student`, run `logger lab-cron` every 2 minutes, from 9:00 to 17:59, Monday to Friday.

> `crontab -e -u student` (root editing another user's crontab). The five
> fields: minute, hour, day of month, month, day of week: `*/2 9-17 * *
> 1-5`. `crontab -l -u student` lists it. `man 5 crontab` has the
> syntax. A file in /etc/cron.d needs a sixth field, the user.

```hint
`crontab -e -u USER` edits a user's crontab. Five fields: minute, hour, day of month, month, day of week; `*/2` and ranges work (`man 5 crontab`).
```

```check
# why: student's crontab has no line running logger lab-cron every 2 minutes, 9 to 17, Monday to Friday
crontab -l -u student 2>/dev/null | awk '$1 == "*/2" && $2 == "9-17" && $3 == "*" && $4 == "*" &&
    tolower($5) ~ /^(1-5|mon-fri)$/ && $6 == "logger" && $7 == "lab-cron" { ok = 1 } END { exit !ok }'
```

```solution
( crontab -l -u student 2>/dev/null; echo '*/2 9-17 * * 1-5 logger lab-cron' ) | crontab -u student -
```

## A timer
Make a systemd timer `lab-clean.timer` that runs `lab-clean.service` every day at 02:00; the service deletes the files in `/var/tmp` whose names end in `.lab`. The timer is running now and starts at boot.

> The service: `/etc/systemd/system/lab-clean.service` with `[Service]`,
> `Type=oneshot` and `ExecStart=/usr/bin/find /var/tmp -name '*.lab'
> -delete`. The timer, same name with `.timer`: `[Timer]` with
> `OnCalendar=*-*-* 02:00:00` and `[Install]` with
> `WantedBy=timers.target`. Then `systemctl daemon-reload` and
> `systemctl enable --now lab-clean.timer` (the timer, not the service).
> `systemd-analyze calendar '*-*-* 02:00'` checks a time expression.

```hint
Two units with the same name: a .service (Type=oneshot, ExecStart=) and a .timer (OnCalendar=, WantedBy=timers.target). Enable the timer, not the service. `systemd-analyze calendar` tests a time.
```

```check
# why: lab-clean.timer is not running and enabled at 02:00 daily, or its service did not delete a .lab file
systemctl is-active -q lab-clean.timer && [ "$(systemctl is-enabled lab-clean.timer 2>/dev/null)" = enabled ] &&
systemctl show -p TimersCalendar lab-clean.timer | grep -q 'OnCalendar=\*-\*-\* 02:00:00' &&
touch /var/tmp/x.lab && systemctl start lab-clean.service && [ ! -e /var/tmp/x.lab ]
```

```solution
printf '[Unit]\nDescription=Remove .lab files from /var/tmp\n\n[Service]\nType=oneshot\nExecStart=/usr/bin/find /var/tmp -name *.lab -delete\n' > /etc/systemd/system/lab-clean.service
printf '[Unit]\nDescription=Daily .lab clean-up\n\n[Timer]\nOnCalendar=*-*-* 02:00:00\n\n[Install]\nWantedBy=timers.target\n' > /etc/systemd/system/lab-clean.timer
systemctl daemon-reload
systemctl enable --now lab-clean.timer
```
