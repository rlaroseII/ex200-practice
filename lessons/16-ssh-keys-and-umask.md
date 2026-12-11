---
title: SSH keys and default permissions
section: Security
learn: ssh-keygen, ssh-copy-id, sshd -T, PermitRootLogin, umask
lab: clean
---
# SSH keys and default permissions

Three things about access. infra has a user `deploy` (password
`Practice-2026`): you will log in to it from server as root with a key
instead of the password, which is how automation and careful admins log
in. Then you tighten server's own ssh server so root cannot log in over
the network. Finally, you give one user a stricter default for the
permissions of the files they make.

```setup host=infra
id deploy >/dev/null 2>&1 || useradd deploy
echo 'deploy:Practice-2026' | chpasswd
rm -rf /home/deploy/.ssh
printf 'PasswordAuthentication yes\n' > /etc/ssh/sshd_config.d/00-lab-passwords.conf
systemctl restart sshd
```

## A key pair
As root on server, make an ssh key pair in root's default place, with no passphrase (fine for this lab; a real key for a person should have one). A key pair is two files: the private key, which never leaves server, and the public key, which you hand to the machines you want to log in to. Check it yourself: `ls -l /root/.ssh/` shows id_ed25519 and id_ed25519.pub.

> `ssh-keygen -t ed25519`, then press Enter at each question to accept
> the default file (`~/.ssh/id_ed25519`) and an empty passphrase. The
> private key is readable by root alone (600); the public one ends in
> `.pub` and is safe to share. `ssh-keygen -t rsa` makes an RSA key
> instead, where a task asks for one.

```hint
`ssh-keygen` makes the pair; Enter at each question takes the default place and no passphrase.
```

```check
# why: root has no key pair at /root/.ssh/id_ed25519 and .pub
[ -f /root/.ssh/id_ed25519 ] && [ -f /root/.ssh/id_ed25519.pub ]
```

```solution
ssh-keygen -q -t ed25519 -N '' -f /root/.ssh/id_ed25519 <<< n >/dev/null || true
```

## Logged in by the key
Put root's public key into deploy's account on infra, so that `ssh deploy@infra` from server's root shell logs in without asking for a password. You type deploy's password once, to install the key. Check it yourself: `ssh deploy@infra hostname` prints infra's name and asks nothing.

> `ssh-copy-id deploy@infra` logs in with the password once and appends
> your public key to `~deploy/.ssh/authorized_keys` on infra, setting
> the file's and folder's permissions as sshd requires (700 for `.ssh`,
> 600 for the file).
>
> sshd ignores keys in files that other users could change, so a
> hand-made `authorized_keys` with loose permissions is a common reason
> a key "does not work". `ssh -v` shows which keys are tried and why one
> is refused.

```hint
One ssh tool copies your public key into another account's authorized_keys (it asks for that account's password once).
```

```check
# why: root on server cannot log in to deploy@infra without a password
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 deploy@infra true
```

```solution
printf '#!/bin/sh\necho Practice-2026\n' > /root/.lab-pw && chmod 700 /root/.lab-pw
SSH_ASKPASS=/root/.lab-pw SSH_ASKPASS_REQUIRE=force ssh-copy-id -o StrictHostKeyChecking=accept-new deploy@infra < /dev/null >/dev/null 2>&1
rm -f /root/.lab-pw
```

## No root logins on server
Make server's sshd refuse logins as root, and apply it by reloading sshd. Root should come in as a named user and then use sudo, so every action has a name on it. Your own session logs in as student, so it is safe. Check it yourself: `sshd -T | grep -i permitrootlogin` prints `permitrootlogin no`.

> The setting is `PermitRootLogin no`. sshd reads the files in
> `/etc/ssh/sshd_config.d/` before the rest of `/etc/ssh/sshd_config`,
> and the first value it reads for a setting wins, so a file there can
> silently override your edit. Put your setting in a file of its own
> that sorts first, or check that directory before editing sshd_config:
>
> ```
> echo 'PermitRootLogin no' > /etc/ssh/sshd_config.d/00-no-root.conf
> sshd -t && systemctl reload sshd
> ```
>
> `sshd -t` checks the configuration for errors, and `sshd -T` prints
> the settings sshd will really use.

```hint
`sshd -T` prints the settings in force. Files in `/etc/ssh/sshd_config.d/` are read first, and the first value given wins. Then reload sshd.
```

```check
# why: sshd's settings in force do not refuse root logins, or sshd is not running
sshd -T 2>/dev/null | grep -qx 'permitrootlogin no' && systemctl is-active -q sshd
```

```solution
printf 'PermitRootLogin no\n' > /etc/ssh/sshd_config.d/00-no-root.conf
systemctl reload sshd
```

## A stricter umask
Make the user `devops`, whose new files are not readable by others: a umask of `027` in their login shell. The umask decides the permissions every new file starts with, so this protects everything they make from now on. Check it yourself: `su - devops -c umask` prints 0027.

> The umask takes permission bits away from the most a new file or
> folder could get: 666 for files, 777 for folders. A umask of 027 takes
> away write for the group and everything for others, so new files get
> 640 (rw-r-----) and new folders 750 (rwxr-x---). The default on RHEL
> is 022.
>
> For one user, add `umask 027` to their `~/.bashrc` (or
> `~/.bash_profile`), owned by them. For every user, a file in
> `/etc/profile.d/` ending in `.sh`. `umask` with no argument prints the
> current one.

```hint
umask takes bits away from 666 and 777. A user's login shell reads files in their home on start.
```

```check
# why: devops is missing, or their login shell's umask is not 027
[ "$(runuser -l devops -c umask 2>/dev/null)" = 0027 ]
```

```solution
useradd -m devops
echo 'umask 027' >> /home/devops/.bashrc
```
