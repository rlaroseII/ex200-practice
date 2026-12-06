---
title: A service on another port
section: Security
learn: semanage port, systemctl enable --now, firewall-cmd, a check from another machine
lab: clean
---
# A service on another port

Server starts this lesson with Apache set to listen on port 82, and it
will not start: SELinux lets the web server bind only to ports labelled
`http_port_t`. Get the page served on port 82, to infra, at every boot.

```setup
rpm -q httpd >/dev/null || dnf -y -q install httpd >/dev/null
sed -i 's/^Listen .*/Listen 82/' /etc/httpd/conf/httpd.conf
echo "port 82 works" > /var/www/html/index.html
systemctl enable -q httpd
systemctl restart httpd 2>/dev/null || true
```

> `systemctl status httpd` and `journalctl -u httpd` show the failure;
> `ausearch -m AVC -ts recent` shows the denial (name_bind on port 82).
> `semanage port -l | grep http` lists the web ports.

## Label the port
Label TCP port 82 `http_port_t`.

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
Start Apache, and have it start at boot. `curl localhost:82` should show the page.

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
Open TCP port 82 in the firewall, now and permanently, so infra can see the page.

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
Reboot server. Apache should be up on 82 and the port still open.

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
