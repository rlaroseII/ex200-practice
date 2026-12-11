---
title: SELinux file contexts
section: Security
learn: ls -Z, ausearch, semanage fcontext, restorecon
lab: clean
---
# SELinux file contexts

Server starts this lesson with Apache serving the folder `/srv/web`, and
the page is refused: the files carry the wrong SELinux type, so the web
server may not read them, whatever their ordinary permissions say. The fix
has to survive a full relabel of the system, which rules out the quick
way. Then the firewall has to let infra see the page.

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

> Every file has a context, `user:role:type:level`; for files it is the
> type (the part ending in `_t`) that the policy looks at. `ls -Z` shows
> it, `ps -Z` shows processes'. `chcon` changes a file's label directly,
> but only until the next relabel or `restorecon`. `semanage fcontext`
> adds a rule to the policy saying what a path's label should be, and
> `restorecon` applies the rules. On the exam, only the rule lasts.

## See why
Find out why before fixing anything: `curl localhost` says 403 Forbidden. Look for the denial with `ausearch -m AVC -ts recent` (or `sealert -a /var/log/audit/audit.log` for an explanation in words), then compare the labels with `ls -Zd /srv/web /var/www/html`. Then press `Enter`.

> An AVC denial names the process's type (scontext, here `httpd_t`), the
> object's type (tcontext) and what was attempted (`read`, `getattr`).
> `/var/www/html` is labelled `httpd_sys_content_t`, a type httpd may
> read; `/srv/web` has the generic `var_t`, which it may not. Permission
> denied with permissions that look right is the sign to look at
> SELinux.

## A rule, applied
Add a file-context rule that labels `/srv/web` and everything in it `httpd_sys_content_t`, then apply it to the files there. Afterwards `curl localhost` shows the page; Apache reads the files at each request, so nothing needs restarting. Check it yourself: `ls -Zd /srv/web /srv/web/index.html` shows httpd_sys_content_t.

> The rule matches paths with a regular expression; `'/srv/web(/.*)?'`
> means the folder itself and anything under it:
>
> ```
> semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?'
> restorecon -Rv /srv/web
> ```
>
> `-a` adds a rule (`-m` modifies one, `-d` deletes one). `restorecon
> -R` walks the folder, `-v` says what it changed, and `-n` only shows
> what it would change. `man semanage-fcontext` has this very example
> near the bottom; `semanage fcontext -l | grep /srv` lists your rule.

```hint
`semanage fcontext -a` adds a rule for a path pattern; it changes no file by itself. The command that applies rules to files comes after. `ls -Z` shows labels.
```

```check
# why: /srv/web is not labelled httpd_sys_content_t by a rule (restorecon would still change something), or the page is not served
[ "$(stat -c %C /srv/web/index.html | cut -d: -f3)" = httpd_sys_content_t ] &&
[ "$(stat -c %C /srv/web | cut -d: -f3)" = httpd_sys_content_t ] &&
[ -z "$(restorecon -Rnv /srv/web)" ] &&
curl -s --max-time 5 http://localhost/ | grep -q 'web from srv'
```

```solution
semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?'
restorecon -R /srv/web
```

## The page, from infra
Let infra see the page too: open the firewall for the `http` service, now and permanently. SELinux and the firewall are separate gates, and a web page needs both open. Check it yourself: `firewall-cmd --list-services` and `--permanent --list-services` both show http.

> ```
> firewall-cmd --add-service=http
> firewall-cmd --permanent --add-service=http
> ```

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
Make the whole system relabel at the next boot (`touch /.autorelabel`), then reboot. The page should still be served, because a relabel applies the rules, and your rule is one of them. A `chcon` fix would be undone here. The relabel makes this boot a minute or two slower. Check it yourself: `curl localhost`.

> A relabel resets every file's context to what the policy's rules say.
> That is why the exam may do one, and why `chcon` is only a test tool.
> `restorecon -Rv /` does the same on a running system.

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
