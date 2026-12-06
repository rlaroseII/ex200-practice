---
title: SSH keys and default permissions
section: Security
learn: ssh-keygen, ssh-copy-id, sshd -T, PermitRootLogin, umask
lab: clean
---
# SSH keys and default permissions

infra has a user `deploy` (password `Practice-2026`). Log in from server
as root with a key instead of the password, tighten server's own sshd,
and give a user a stricter default for new files.

```setup host=infra
id deploy >/dev/null 2>&1 || useradd deploy
echo 'deploy:Practice-2026' | chpasswd
rm -rf /home/deploy/.ssh
printf 'PasswordAuthentication yes\n' > /etc/ssh/sshd_config.d/00-lab-passwords.conf
systemctl restart sshd
```

## A key pair
As root on server, make a key pair (no passphrase, for this lab) in root's default place.

> `ssh-keygen -t ed25519` and Enter at each question: the private key is
> `~/.ssh/id_ed25519`, the public one ends in `.pub`.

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
Put root's public key in deploy's account on infra, so `ssh deploy@infra` from server's root asks for no password.

> `ssh-copy-id deploy@infra` (the password, once). It appends the key to
> `~deploy/.ssh/authorized_keys` and sets that file's permissions;
> sshd ignores a key whose files others can write.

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
Make server's sshd refuse logins as root, and apply it (reload sshd). Your own session is not root over ssh, so it is safe.

> `sshd -T` prints the settings sshd really uses. Files in
> `/etc/ssh/sshd_config.d/` are read first, and the first value given
> for a setting wins: look there before editing sshd_config.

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
Make the user `devops`, whose new files are not readable by others: umask `027` in their login shell.

> umask takes bits away from 666 (files) and 777 (folders): 027 gives
> 640 and 750. Per user: `~/.bashrc` (or `~/.bash_profile`); for
> everyone: a file in `/etc/profile.d/`.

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
