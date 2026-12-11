---
title: The lab, and how a lesson goes
section: Getting started
learn: a shell on server, root, a file checked by cnotes, a reboot
lab: clean
---
# The lab, and how a lesson goes

Everything in this course is done on server, the lab's virtual machine,
not on this computer. server is yours to break: a lesson that needs a
clean machine puts it back first. Each step below is checked on server
every few seconds, the way the exam is graded, by looking at the state of
the system; do what the step says and the box moves on by itself. This
first lesson is about the lab itself: getting a shell on it, becoming
root, finding the manuals, and rebooting.

## A shell on server
Open a shell on server and become root, then make the file `/root/ready`. Press `$`: a shell on server opens beside these notes. Check the prompt says `student@server` (your own computer's name means you are in the wrong place), run `sudo -i` to become root as you will be on the exam, then `touch /root/ready`. Check it yourself: `ls -l /root/ready`.

> `$` runs ssh to the lesson's machine and opens it in a pane beside the
> notes. To leave it, `exit` twice (once for root, once for the shell);
> `$` again opens a new one. From a terminal of your own, `lab/ssh
> server` (or `lab/ssh infra`) in the course's folder does the same.
>
> On the exam you log in as a normal user and work as root. `sudo -i`
> gives you a root login shell (root's environment, root's home); `sudo
> COMMAND` runs a single command as root. The prompt ends in `#` for
> root and `$` for everyone else: glance at it before every command that
> changes the system.
>
> `touch FILE` makes an empty file, or updates the time of one that
> exists.

```hint
The box's foot says the key that opens a shell beside the notes. After that, the command for root, then one that makes an empty file.
```

```check
# why: /root/ready is not there yet (made as root, on server)
test -f /root/ready
```

```solution
touch /root/ready
```

## Words in a file
Put exactly the line `server is mine` into `/root/ready`, replacing whatever is in it. Use `echo` to print the line and the `>` redirection to send it into the file. Check it yourself: `cat /root/ready` shows that one line and nothing else.

> Every command writes its output to standard output, which is normally
> the screen. A redirection sends it somewhere else instead: `> FILE`
> sends it into FILE, making the file if needed and replacing what was
> in it; `>> FILE` adds it to the end instead.
>
> Quotes keep the words together as one argument and stop the shell from
> reading anything special in them: `echo 'server is mine' >
> /root/ready`. Single quotes keep everything as written; double quotes
> still expand `$VARIABLES`.

```hint
`echo` prints a line; one redirection sign sends it into a file, replacing what is there.
```

```check
# why: /root/ready does not hold exactly the line: server is mine
grep -qx 'server is mine' /root/ready
```

```solution
echo 'server is mine' > /root/ready
```

## The documentation
The exam has no Internet, but every machine has its manuals, and knowing how to search them is worth more than memorising options. Find the man page that describes the format of `/etc/fstab` and put its section number, the number alone, in `/root/fstab-section`. Check it yourself: `cat /root/fstab-section`.

> The manual is split into numbered sections: 1 for user commands, 5 for
> file formats (fstab, crontab, sudoers), 8 for administration commands
> (mount, useradd). The same name can be in more than one section, so
> `man 5 crontab` and `man 1 crontab` are different pages.
>
> `man -k WORD` (the same as `apropos WORD`) searches the one-line
> descriptions of every page and lists each with its section in
> brackets, such as `fstab (5)`. Inside a page, `/word` searches
> forward, `n` goes to the next match, `G` to the end (where the
> EXAMPLES section usually is), and `q` quits.
>
> Two more places: `info coreutils` is the GNU tools' longer manual, and
> `/usr/share/doc/PACKAGE` holds examples and sample configuration files
> (chrony's has a sample `chrony.conf`).

```hint
`man -k` searches the manuals' one-line descriptions. Manual sections are numbered: one of them is for file formats.
```

```check
# why: /root/fstab-section does not hold the right section number
[ "$(tr -d '[:space:]' < /root/fstab-section 2>/dev/null)" = 5 ]
```

```solution
echo 5 > /root/fstab-section
```

## A reboot
Reboot server with `systemctl reboot`. The exam grades every machine after rebooting it, so anything you set up only for now is a task not done; practise checking your work after a reboot from the start. Your ssh pane closes; in a minute or so server is back, and the check sees that `/root/ready` survived. Press `$` to open a new shell.

> `systemctl reboot` (or `reboot`, or `shutdown -r now`) stops every
> service in order, then restarts the machine. While it is down, ssh
> cannot reach it: wait, then reconnect.
>
> Every storage, network and service lesson in this course ends with a
> reboot for the same reason the exam does it: a file system mounted by
> hand, an address set with `ip`, a service started but not enabled, all
> vanish at the next boot. Get used to asking "and after a reboot?" of
> every change you make.
>
> If server does not come back, `lab/console server` on this computer
> shows its screen, as a monitor would.

```hint
systemd has a command for it. The check waits for the machine to come back.
```

```check rebooted
# why: server has not rebooted since this step began, or /root/ready changed
grep -qx 'server is mine' /root/ready
```

```solution
systemctl reboot
```
