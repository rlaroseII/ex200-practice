---
title: Copying between machines, and permission problems
section: File systems
learn: scp and rsync over ssh, sftp, chmod and chown, setgid folders, finding what blocks a user
lab: clean
---
# Copying between machines, and permission problems

ssh carries files too: `scp` copies them, `rsync -a` copies only what
changed (and keeps permissions and times), and `sftp` is an interactive
session for browsing and fetching. infra has the user `student` (password
`student`) and accepts passwords; the lab's infra does, and the exam's
machines may not. On server, `/srv/reports` holds the quarter's reports,
and there is a team folder its team cannot use. You copy the first and fix
the second.

```setup
mkdir -p /srv/reports /srv/team
t=$(date +%s)
for q in 1 2 3 4; do echo "report for Q$q ($t)" > /srv/reports/q$q.txt; done
getent group team >/dev/null || groupadd team
for u in ana ben; do id "$u" >/dev/null 2>&1 || useradd -G team "$u"; done
chown root:root /srv/team
chmod 755 /srv/team
echo 'team notes' > /srv/team/notes.txt
chmod 600 /srv/team/notes.txt
```

## To infra
As root on server, copy the folder `/srv/reports` with its files to infra, as `/home/student/reports`, owned by student there. Copying as the remote user makes them the owner, with no extra step. Check it yourself: `ssh student@infra ls -l reports` lists the files, owned by student.

> ```
> scp -r /srv/reports student@infra:
> ```
>
> `-r` copies a folder and what is in it. The `:` with nothing after it
> means the remote user's home folder. `rsync -av /srv/reports
> student@infra:` does the same, and run again it copies only what
> changed. Files arrive owned by the login you copied as.

```hint
`scp -r` copies a folder over ssh (`rsync -a` is another way). Log in as student there, so the files are student's.
```

```check
# why: infra has no /home/student/reports matching server's, owned by student
printf '#!/bin/sh\necho student\n' > /root/.lab-pw-check && chmod 700 /root/.lab-pw-check
r=$(SSH_ASKPASS=/root/.lab-pw-check SSH_ASKPASS_REQUIRE=force ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 \
    student@infra 'cat reports/q1.txt reports/q2.txt reports/q3.txt reports/q4.txt && stat -c %U reports/q1.txt' < /dev/null 2>/dev/null)
rm -f /root/.lab-pw-check
[ "$r" = "$(cat /srv/reports/q1.txt /srv/reports/q2.txt /srv/reports/q3.txt /srv/reports/q4.txt; echo student)" ]
```

```solution
printf '#!/bin/sh\necho student\n' > /root/.lab-pw && chmod 700 /root/.lab-pw
SSH_ASKPASS=/root/.lab-pw SSH_ASKPASS_REQUIRE=force scp -o StrictHostKeyChecking=accept-new -r /srv/reports student@infra: < /dev/null >/dev/null 2>&1
rm -f /root/.lab-pw
```

## A folder for a team
Make `/srv/team` a folder where the members of the group `team` (ana and ben) can create, read and change files; others cannot even enter it; and new files in it belong to the group `team`. ana and ben must be able to read and change the existing `notes.txt` too. This is the standard shared-folder pattern. Check it yourself: `ls -ld /srv/team` shows `drwxrws---` and group team, and `su - ana -c 'touch /srv/team/x'` works.

> Three parts. The group owns the folder and what is in it: `chgrp -R
> team /srv/team`. The folder's mode is 2770: rwx for the owner and the
> group, nothing for others, and the 2 sets the setgid bit, which makes
> new files take the folder's group instead of their creator's:
>
> ```
> chmod 2770 /srv/team
> chmod 660 /srv/team/notes.txt
> ```
>
> Test as the users themselves: `su - ana -c 'echo hi >>
> /srv/team/notes.txt'`. When access is denied on the exam, read the
> error, then `ls -ld` each folder along the path: a user needs `x` on
> every folder to reach a file in it.

```hint
The folder's group, then its mode: one extra bit (the setgid bit) makes new files take the folder's group. The file needs the group's read and write too. Test with `su - ana -c '...'`.
```

```check
# why: /srv/team is not group team with mode 2770, or ana and ben cannot share files there (or others can enter)
[ "$(stat -c '%G %a' /srv/team)" = 'team 2770' ] &&
su -s /bin/sh ana -c 'echo a >> /srv/team/notes.txt && touch /srv/team/from-ana' 2>/dev/null &&
[ "$(stat -c %G /srv/team/from-ana)" = team ] &&
su -s /bin/sh ben -c 'cat /srv/team/from-ana >/dev/null && echo b >> /srv/team/notes.txt' 2>/dev/null &&
! su -s /bin/sh student -c 'ls /srv/team' >/dev/null 2>&1
s=$?
rm -f /srv/team/from-ana
exit $s
```

```solution
chgrp -R team /srv/team
chmod 2770 /srv/team
chmod 660 /srv/team/notes.txt
```
