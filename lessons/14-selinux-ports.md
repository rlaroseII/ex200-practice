---
title: A service on another port
section: Security
learn: semanage port, systemctl enable --now, firewall-cmd, a check from another machine
lab: clean
---
# A service on another port

Server starts this lesson with Apache configured to listen on port 82, and
it will not start: SELinux lets the web server bind only to ports labelled
`http_port_t`, and 82 is not one of them. The task: Apache serving on port
82, reachable from infra, at every boot. Three gates are involved here:
SELinux's port label, the service itself, and the firewall.

```setup
rpm -q httpd >/dev/null || dnf -y -q install httpd >/dev/null
sed -i 's/^Listen .*/Listen 82/' /etc/httpd/conf/httpd.conf
echo "port 82 works" > /var/www/html/index.html
systemctl enable -q httpd
systemctl restart httpd 2>/dev/null || true
```

> `systemctl status httpd` and `journalctl -u httpd` show that it failed
> ("Permission denied: could not bind to address"), and `ausearch -m AVC
> -ts recent` shows the SELinux denial: `name_bind` on port 82.
> `semanage port -l | grep http` lists the ports each web type allows.

## Label the port
Label TCP port 82 `http_port_t`, so the web server may bind to it. The label lives in the policy, so it is permanent. Check it yourself: `semanage port -l | grep '^http_port_t'` includes 82.

> `semanage port -a -t TYPE -p PROTOCOL PORT` adds a label:
>
> ```
> semanage port -a -t http_port_t -p tcp 82
> ```
>
> If the port already had another label, use `-m` (modify) instead of
> `-a`. `man semanage-port` has examples.

```hint
`semanage port -l | grep http` lists which ports Apache may use; `semanage port -a` adds one, with a type and a protocol.
```

```check
# why: TCP port 82 is not labelled http_port_t
semanage port -l | awk '$1 == "http_port_t" && $2 == "tcp"' | grep -qE '(^|[ ,])82(,|$| )'
```

```solution
semanage port -a -t http_port_t -p tcp 82
```

## Running, and at boot
Start Apache now, and make it start at every boot. With the port labelled, it can bind now. Check it yourself: `systemctl is-active httpd` and `systemctl is-enabled httpd` print active and enabled, and `curl localhost:82` shows the page.

> `systemctl enable --now httpd` does both in one command. If it still
> fails, `journalctl -u httpd -n 20` shows the latest messages.

```hint
One systemctl command starts a service and enables it. `systemctl status httpd` shows why it failed, if it does.
```

```check
# why: httpd is not running and enabled, or does not answer on port 82
systemctl is-active -q httpd && systemctl is-enabled -q httpd &&
curl -s --max-time 5 http://localhost:82/ | grep -q 'port 82 works'
```

```solution
systemctl enable -q --now httpd
systemctl restart httpd
```

## From infra
Open TCP port 82 in the firewall, now and permanently, so infra can see the page. The `http` service would not help: it opens port 80, not 82. Check it yourself: `firewall-cmd --list-ports` and `--permanent --list-ports` show 82/tcp.

> ```
> firewall-cmd --add-port=82/tcp
> firewall-cmd --permanent --add-port=82/tcp
> ```

```hint
A port in the firewall: NUMBER/PROTOCOL, both sets of rules.
```

```check host=infra
# why: infra cannot reach port 82 on server: is it open in the firewall?
curl -s --max-time 5 http://server:82/ | grep -q 'port 82 works'
```

```solution
firewall-cmd -q --permanent --add-port=82/tcp
firewall-cmd -q --reload
```

## After a reboot
Reboot server. Apache should be up on port 82 by itself, and the port still open. Check it yourself: `systemctl status httpd` and `curl localhost:82`.

> All three changes are persistent: the port label is in the policy, the
> service is enabled, and the firewall rule is permanent.

```hint
The port label and the firewall rule are both permanent if you made them so; the service must be enabled.
```

```check rebooted
# why: server has not rebooted yet, or httpd, the port or the firewall rule did not come back
systemctl is-active -q httpd && firewall-cmd -q --query-port=82/tcp &&
curl -s --max-time 5 http://localhost:82/ | grep -q 'port 82 works'
```

```solution
systemctl reboot
```
