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
| `lab/ssh server` | a shell on a machine (`lab/ssh infra` for the other), as student; `sudo -i` for root |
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
| server | 192.168.150.10 | where you work: 2 GiB, a 20 GiB system disk, spare disks vdb (2 GiB), vdc (2 GiB), vdd (1 GiB); a second network card, unconfigured; SELinux enforcing, firewalld running and no repositories enabled, as on the exam |
| infra | 192.168.150.20 | what server uses: NFS exports (/exports/shared, /exports/home), a time source, a package repository (`http://infra.lab.example/repo`) and a package file (`/rpms`); accepts passwords over ssh; 1 GiB |

Logins: `student` / `student` (sudo without a password), `root` / `redhat`.
Both machines are reachable only from this computer. `ssh -F lab/ssh_config
server` reaches server from the course's folder.

Lessons that start clean put server back to its clean copy first. Some then
set server up: a volume to grow, a web server SELinux refuses, SELinux left
permissive. Checks that matter from outside (is the page reachable through
the firewall?) run on infra.

## What it covers

Every objective in Red Hat's published list for EX200 (RHEL 10) has a
lesson.

| Objective group | Lessons |
|---|---|
| 1. Essential tools | 01 The lab (ssh, documentation), 02 Redirection and grep, 03 Archives, 04 Links and find |
| 2. Manage software | 17 Packages and repositories, 18 Flatpak |
| 3. Shell scripts | 19 Shell scripts |
| 4. Operate running systems | 20 Targets and services, 21 The boot loader and getting in without a password, 22 Processes, priorities, tuning profiles, 23 Logs and the journal, 29 Copying between machines |
| 5. Local storage | 08 A partition, 09 Logical volumes, 10 Grow a volume, 27 VFAT, XFS by label, swap |
| 6. File systems | 08, 09, 10, 27, 28 NFS and autofs, 29 Permission problems |
| 7. Deploy and maintain | 24 at, cron and timers, 25 Time from infra, 20 (services, default target), 21 (boot loader), 17 (packages) |
| 8. Basic networking | 26 Addresses, names and the hostname, 11 (the firewall) |
| 9. Users and groups | 05 Users and groups, 06 Password aging, 07 Privileged access |
| 10. Security | 11 The firewall, 12 SELinux modes, 13 File contexts, 14 A service on another port, 15 Booleans, 16 SSH keys and umask |

Lesson 18 (Flatpak) downloads from Flathub, so server needs the Internet
for it (it has it, through this computer). Lesson 21 is done from
server's console (`lab/console server`).

## Mock exams

Two full practice exams in `questions/`, 20 and 18 tasks across every
objective group, 3 hours each, graded the way Red Hat grades: server is
rebooted first, and each task is checked on the machine's state.

```sh
cnotes course . --quiz                       # pick one
cnotes course . --quiz --exam "Mock exam B"
```

Each starts from a clean server with its own setup (exam B with an
unknown root password: the console comes first). In a task, `s` opens a
shell on server; Enter goes on, and the tasks are graded at the end.
`--practice` checks each task as you go instead, with no clock. The 70%
pass mark is this course's: Red Hat does not publish how it weighs tasks.

## Is every lesson right?

`cnotes course . --verify` puts server back to clean, runs each step's
solution, and checks that the step's check then passes (and warns when a
check passes before its solution: a check that checks nothing). Run it
after changing a lesson; `--lesson N` for one.

Lessons 02, 05, 06, 07 and 19, and lesson 29's permission step, have been
verified against a stand-in machine, and lesson 16's key and umask steps
by hand. The rest need the real lab (RHEL paths, spare disks, SELinux,
firewalld, reboots): run `--verify` on it before trusting them. It takes
a while (every lesson resets server, and many reboot it); `--lesson N`
and `--exam NAME` verify one at a time.

## Writing a lesson

A lesson is a Markdown file in `lessons/`. The format is in cnotes's
[docs/COURSES.md](https://github.com/rlaroseII/cnotes/blob/main/docs/COURSES.md).
In short: `## ` headings are steps; a `check` block is a script that exits
0 when the step is done (run as root on server); a `solution` block is how
it is done, for `--verify` and the Solutions notes; a `hint` block is the
nudge `h` shows first, short of the answer; `> ` lines are reading that
stays in the lesson's note.

Every check tests the end state, not the commands used, and every lesson
that changes storage, networking or services ends with a reboot.

## License

MIT. Written by Rick Larose.
