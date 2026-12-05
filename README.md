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

Everything runs on one computer: the two machines are virtual machines on
it, made by one script. You need Fedora or RHEL (x86_64) with
virtualization turned on in the firmware, about 4 GB of memory and 10 GB of
disk to spare, and sudo.

```sh
git clone https://github.com/rlaroseII/ex200-practice
cd ex200-practice
lab/up                  # 10-15 minutes the first time
cnotes course .
```

`lab/up` does all of it:

1. checks the computer (CPU virtualization, memory, disk, that
   192.168.150.0/24 is free);
2. installs KVM, libvirt and virt-install if they are missing, and adds you
   to the libvirt group;
3. makes two libvirt networks (`ex200-lab`, NAT, with fixed addresses; and
   `ex200-nic2`, with none, for the networking lessons) and a storage pool
   in /var/lib/libvirt/images/ex200;
4. downloads AlmaLinux 10's cloud image (about 500 MB, once) and checks it
   against AlmaLinux's published sha256;
5. makes both machines with cloud-init, sets them up (`lab/provision-*.sh`),
   and keeps a clean copy of each system disk.

Run it again any time: it starts the machines if they are stopped, and
`lab/up --rebuild` makes them from scratch.

| Script | What it does |
|---|---|
| `lab/up` | build, or start what is built |
| `lab/reset clean [server infra]` | a machine back to clean, in about a minute (cnotes runs it before lessons that start clean) |
| `lab/console server` | the machine's console, for when ssh cannot reach it (Ctrl-] leaves) |
| `lab/down` | remove the machines (`--all`: the networks, pool and image too) |

To practise on RHEL 10 itself: download the RHEL 10 KVM guest image from
Red Hat (a free developer account), then
`EX200_IMAGE_URL=file:///path/to/rhel-10.qcow2 EX200_IMAGE_SHA256=<its sha256> lab/up --rebuild`.
Not tested yet: a RHEL image needs registering (`subscription-manager`)
before the set-up's `dnf install` works, and lab/up does not do that.

## The lab

| Machine | Address | What it is for |
|---|---|---|
| server | 192.168.150.10 | where you work: 2 GiB, a 20 GiB system disk, spare disks vdb (2 GiB), vdc (2 GiB), vdd (1 GiB); a second network card, unconfigured; SELinux enforcing and firewalld running, as on the exam |
| infra | 192.168.150.20 | what server uses: NFS exports (/exports/shared, /exports/home), a time source; 1 GiB |

Logins: `student` / `student` (sudo without a password), `root` / `redhat`.
Both machines are reachable only from this computer. `ssh -F lab/ssh_config
server` reaches server from the course's folder.

Lessons that start clean put server back to its clean copy first. Some then
set server up: a volume to grow, a web server SELinux refuses, SELinux left
permissive. Checks that matter from outside (is the page reachable through
the firewall?) run on infra.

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
