---
course: ex200-practice
title: EX200 practice
hosts: [server, infra]
ssh_config: lab/ssh_config
check_shell: sudo -n bash -s
reset: lab/reset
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

1. On this computer (Fedora or RHEL, x86_64, with virtualization turned on,
   4 GB of memory and 10 GB of disk to spare), in this course's folder:
   `lab/up`. It installs KVM and libvirt if they are missing, downloads
   AlmaLinux 10, and makes both machines, here, on this computer. The first
   time takes 10 to 15 minutes.
2. `cnotes course .` (it asks once more, because `lab/up` wrote the
   ssh_config it shows you).

The machines keep running after you leave cnotes; `lab/up` starts them
again after this computer restarts. `lab/console server` is server's own
screen, for when ssh cannot reach it.

## How a lesson goes

- You work on server, not on this computer. The box at the bottom says
  what to do; `$` opens a shell on the lesson's machine beside the notes
  (its prompt says `student@server`), and `sudo -i` there, as on the exam.
  From a terminal of your own: `lab/ssh server` in this folder.
- The box says the task, why it matters, and a command to check your own
  work. The lesson's note, open beside it, explains the commands and the
  mistakes people make: read it when the task is new to you.
- Each step is checked every few seconds. Do it, and the box moves on.
- `h` gives a hint without the answer; `h` again shows the solution.
- Lessons that start from a clean machine say so; cnotes puts the machine
  back first.
- Stuck: the Solutions folder has each step's answer. `Ctrl-T` skips.
- What each check saw goes in records/: your own notes of the course.

> The exam is 3 hours, on live systems, with no Internet. Red Hat checks
> each system's state after a reboot: a change that is gone after a reboot
> is a task not done. The lessons reboot for that reason.
