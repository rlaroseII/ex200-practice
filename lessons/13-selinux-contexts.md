---
title: SELinux file contexts
section: Security
learn: ls -Z, ausearch, semanage fcontext, restorecon
lab: clean
---
# SELinux file contexts

Server starts this lesson with Apache serving `/srv/web`, and the page is
refused: the files carry the wrong SELinux type. Fix the label so it
survives a relabel, and open the firewall so infra can see the page.

```setup
rpm -q httpd >/dev/null || dnf -y -q install httpd >/dev/null
mkdir -p /srv/web
echo "web from srv" > /srv/web/index.html
cat > /etc/httpd/conf.d/srv-web.conf <<'X'
DocumentRoot "/srv/web"
<Directory "/srv/web">
    Require all granted
</Directory>
X
systemctl enable -q --now httpd
systemctl restart httpd
```

> Each file has a context, `user:role:type:level`; for files the type is
> what matters. `ls -Zd /srv/web /var/www/html` shows the difference.
> `chcon` changes a label until the next relabel; `semanage fcontext`
> adds a rule to the policy and `restorecon` applies the rules. The exam
> may relabel: only the rule lasts.

## See why
`curl localhost` says 403 Forbidden. Find the denial: `ausearch -m AVC -ts recent` (or `sealert -a /var/log/audit/audit.log`), and compare `ls -Zd /srv/web` with `ls -Zd /var/www/html`. Then `Enter`.

## A rule, applied
Add a rule that labels `/srv/web` and everything in it `httpd_sys_content_t`, and apply it to the files there.

> `semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?'`, then
> `restorecon -Rv /srv/web`. `man semanage-fcontext` has this example at
> the bottom; `restorecon -Rnv` shows what it would change.

```hint
`semanage fcontext -a` adds a rule for a path pattern; it changes no file by itself. The command that applies rules to files comes after. `ls -Z` shows labels.
```

```check
# why: /srv/web is not labelled httpd_sys_content_t by a rule (restorecon would still change something)
[ "$(stat -c %C /srv/web/index.html | cut -d: -f3)" = httpd_sys_content_t ] &&
[ "$(stat -c %C /srv/web | cut -d: -f3)" = httpd_sys_content_t ] &&
[ -z "$(restorecon -Rnv /srv/web)" ]
```

```solution
semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?'
restorecon -R /srv/web
```

## The page, here
`curl localhost` should now show the page.

```hint
If the labels are right, Apache may only need to read the files again. `journalctl -u httpd` and `ausearch -m avc` say what it was refused.
```

```check
# why: http://localhost/ does not serve the page yet (Apache's error log, and ausearch -m avc, say why)
curl -s --max-time 5 http://localhost/ | grep -q 'web from srv'
```

```solution
systemctl restart httpd
```

## The page, from infra
Let infra see it too: open the firewall for http, now and permanently.

```hint
Same as in the firewall lesson: a service, both sets of rules.
```

```check host=infra
# why: infra cannot get the page from server: is http open in the firewall?
curl -s --max-time 5 http://server/ | grep -q 'web from srv'
```

```solution
firewall-cmd -q --permanent --add-service=http
firewall-cmd -q --reload
```

## After a relabel and a reboot
Make the whole system relabel at the next boot (`touch /.autorelabel`), then reboot. The page should still be served: only a rule survives a relabel. (The relabel makes this boot slower.)

```hint
A relabel applies the rules to every file: `chcon` changes would be lost, rules are not. The step says the file to make.
```

```check rebooted
# why: server has not rebooted with a relabel yet, or the page or its labels did not survive it
[ ! -e /.autorelabel ] && [ "$(stat -c %C /srv/web/index.html | cut -d: -f3)" = httpd_sys_content_t ] &&
curl -s --max-time 5 http://localhost/ | grep -q 'web from srv'
```

```solution
touch /.autorelabel
systemctl reboot
```
