---
course: ex200-practice
title: EX200 practice
hosts: [server, infra]
ssh_config: lab/ssh_config
check_shell: sudo -n bash -s
reset: sh lab/reset
---
# EX200 practice

Hands-on practice for the RHCSA exam (EX200, RHEL 10), on two virtual
machines of your own. Every step is checked on the machine itself: cnotes
moves on when the system is in the state the step asks for, the way the
exam is graded.

This is not Red Hat's course and has no exam content in it. It follows the
exam's published objectives, which say what the exam may ask about, not
which tasks it gives.

## Before the first lesson

1. On this computer (Fedora or RHEL, with KVM): `sudo dnf install vagrant
   libvirt vagrant-libvirt`, and add yourself to the libvirt group.
2. In this course's folder: `sh lab/up`. It starts both machines, writes
   `lab/ssh_config`, and keeps a clean snapshot of each. The first time
   takes a while (it downloads the image).
3. `cnotes course .` (it asks once more, because `lab/up` wrote the
   ssh_config it shows you).

## How a lesson goes

- The box at the bottom says what to do. `$` opens a shell on the lesson's
  machine beside the notes; `sudo -i` there, as on the exam.
- Each step is checked every few seconds. Do it, and the box moves on.
- Lessons that start from a clean machine say so; cnotes puts the machine
  back first.
- Stuck: the Solutions folder has each step's answer. `Ctrl-T` skips.
- What each check saw goes in records/: your own notes of the course.

> The exam is 3 hours, on live systems, with no Internet. Red Hat checks
> each system's state after a reboot: a change that is gone after a reboot
> is a task not done. The lessons reboot for that reason.
