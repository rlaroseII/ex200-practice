---
title: at, cron and timers
section: Maintaining systems
learn: at and atq, crontab -e -u, the five fields, a systemd timer and its service
lab: clean
---
# at, cron and timers

Three ways to run something later. `at` runs a command once, at a given
time. cron runs commands on a repeating schedule, from a table per user. A
systemd timer also runs on a schedule, but runs a service, so it gets the
service's logging in the journal, its dependencies, and `systemctl
list-timers` to see when it runs next. The exam can ask for any of the
three.

## Once, tonight
Make an at job that runs `date > /root/at-ran` at 23:45 today. at suits one-off jobs: a change to make after hours, a reboot at night. Check it yourself: `atq` lists a job for 23:45, and `at -c NUMBER | tail -3` shows the command.

> `at 23:45` opens a prompt: type the command, Enter, then Ctrl-d to
> save the job. In one line: `echo 'date > /root/at-ran' | at 23:45`.
> Times like `now + 2 hours`, `noon tomorrow` and `23:45 2027-01-31`
> work too.
>
> `atq` lists waiting jobs with their numbers, `at -c N` shows one (its
> command is at the end), and `atrm N` removes it. The atd service must
> be running for jobs to run.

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
As the user `student`, run `logger lab-cron` every 2 minutes, from 9:00 to 17:59, Monday to Friday. A user's cron jobs run as that user, so this belongs in student's crontab, not root's. Check it yourself: `crontab -l -u student` shows the line.

> `crontab -e -u student` opens student's crontab in an editor (root may
> edit any user's; a user runs `crontab -e` for their own). A line is
> five time fields, then the command:
>
> ```
> */2 9-17 * * 1-5 logger lab-cron
> ```
>
> The fields are minute, hour, day of the month, month, and day of the
> week (0 or 7 is Sunday). `*/2` is every second value, `9-17` the hours
> 9 to 17 (so up to 17:59), `1-5` Monday to Friday. `man 5 crontab` has
> the full syntax. A file in `/etc/cron.d/` needs a sixth field, the
> user, before the command.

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
Make a systemd timer, `lab-clean.timer`, that runs `lab-clean.service` every day at 02:00; the service deletes the files in `/var/tmp` whose names end in `.lab`. The timer should be running now and start at boot. A timer and its service are two unit files with the same name. Check it yourself: `systemctl list-timers lab-clean.timer` shows the next run at 02:00.

> The service, `/etc/systemd/system/lab-clean.service`:
>
> ```
> [Unit]
> Description=Remove .lab files from /var/tmp
>
> [Service]
> Type=oneshot
> ExecStart=/usr/bin/find /var/tmp -name '*.lab' -delete
> ```
>
> The timer, `/etc/systemd/system/lab-clean.timer`:
>
> ```
> [Unit]
> Description=Daily .lab clean-up
>
> [Timer]
> OnCalendar=*-*-* 02:00:00
>
> [Install]
> WantedBy=timers.target
> ```
>
> Then `systemctl daemon-reload` and `systemctl enable --now
> lab-clean.timer`: enable the timer, not the service. `systemd-analyze
> calendar '*-*-* 02:00'` checks a time expression and shows when it
> next matches. `systemctl start lab-clean.service` runs the job once,
> to test it.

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
