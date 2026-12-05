# EX200 practice

Hands-on lessons for the RHCSA exam (EX200, RHEL 10), run by
[cnotes](https://github.com/rlaroseII/cnotes) on two virtual machines of
your own. Each step is checked on the machine itself: cnotes moves on when
the system is in the state the step asks for, which is how the exam is
graded.

This is an independent practice course. It is not affiliated with or
endorsed by Red Hat, and it contains no exam content: it follows the
exam's published objectives, which say what the exam may cover.

## Start

On a Fedora or RHEL computer with KVM:

```sh
sudo dnf install vagrant libvirt vagrant-libvirt
sudo usermod -aG libvirt "$USER"        # then log in again
git clone https://github.com/rlaroseII/ex200-practice
cd ex200-practice
sh lab/up                               # both machines, a clean snapshot of each
cnotes course .
```

`lab/up` uses the AlmaLinux 10 image. To practise on RHEL 10 itself, build
a box with image-builder (`image-builder build --distro rhel-10.0
vagrant-libvirt`), add it with `vagrant box add`, and set `EX200_BOX` to its
name before `lab/up`.

`sh lab/down` removes the machines.

## The lab

| Machine | Address | What it is for |
|---|---|---|
| server | 192.168.150.10 | where you work: spare disks vdb (2 GiB), vdc (2 GiB), vdd (1 GiB); a second network card, unconfigured; SELinux enforcing and firewalld running, as on the exam |
| infra | 192.168.150.20 | what server uses: NFS exports (/exports/shared, /exports/home), a time source |

Lessons that start clean put server back to its `clean` snapshot first.
Some then set server up: a volume to grow, a web server SELinux refuses, SELinux left permissive. Checks that matter from outside (is the page reachable through the firewall?) run on infra.

## What it covers so far

| Objective group | Lessons | Status |
|---|---|---|
| 1. Essential tools | 02 Redirection and grep, 03 Archives, 04 Links and find | started |
| 2. Manage software | | to write |
| 3. Shell scripts | | to write |
| 4. Operate running systems | | to write (boot targets, recovery, processes, tuned, journal) |
| 5. Local storage | 08 A partition, 09 Logical volumes, 10 Grow a volume | started |
| 6. File systems | 08, 09 (XFS, ext4, mounts by UUID) | started (VFAT, NFS, autofs to write) |
| 7. Deploy and maintain | | to write (at, cron, timers, chrony, bootloader) |
| 8. Basic networking | | to write (nmcli on the second card, IPv6, hostname) |
| 9. Users and groups | 05 Users and groups, 06 Password aging, 07 Privileged access | done |
| 10. Security | 11 The firewall, 12 SELinux modes, 13 File contexts, 14 A service on another port, 15 Booleans, 16 SSH keys and umask | done |
| Mock exams | | to write: timed, every group, one reboot |

## Is every lesson right?

`cnotes course . --verify` puts server back to clean, runs each step's
solution, and checks that the step's check then passes (and warns when a
check passes before its solution: a check that checks nothing). Run it
after changing a lesson; `--lesson N` for one.

Lessons 02, 05, 06 and 07 have been verified against a stand-in machine,
and lesson 16's key and umask steps by hand. The rest need the real lab
(RHEL paths, spare disks, SELinux, firewalld, reboots): run `--verify` on
it before trusting them.

## Writing a lesson

A lesson is a Markdown file in `lessons/`. The format is in cnotes's
[docs/COURSES.md](https://github.com/rlaroseII/cnotes/blob/main/docs/COURSES.md).
In short: `## ` headings are steps; a `check` block is a script that exits
0 when the step is done (run as root on server); a `solution` block is how
it is done, for `--verify` and the Solutions notes; `> ` lines are reading
that stays in the lesson's note.

Every check tests the end state, not the commands used, and every lesson
that changes storage, networking or services ends with a reboot.

## License

MIT. Written by Rick Larose.
