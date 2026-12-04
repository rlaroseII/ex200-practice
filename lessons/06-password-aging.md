---
title: Password aging
section: Users and groups
learn: chage for one user, login.defs for every new one
lab: clean
---
# Password aging

`chage` changes one account's aging; `/etc/login.defs` sets what new
accounts get.

## Every 90 days
Make the user `kate`, and set her password to be changed every 90 days at most.

> `chage -M DAYS USER`; `chage -l USER` shows it.

```check
[ "$(awk -F: '$1 == "kate" { print $5 }' /etc/shadow)" = 90 ]
```

```solution
useradd kate
chage -M 90 kate
```

## An account that ends
Make `kate`'s account expire on 2027-12-31.

> `chage -E YYYY-MM-DD USER`. In /etc/shadow it is kept as days since 1970.

```check
[ "$(awk -F: '$1 == "kate" { print $8 }' /etc/shadow)" = "$(( $(date -ud 2027-12-31 +%s) / 86400 ))" ]
```

```solution
chage -E 2027-12-31 kate
```

## A change at the next login
Make `kate` change her password the next time she logs in.

> `chage -d 0 USER`: the last change "on day 0" means it is due now.

```check
[ "$(awk -F: '$1 == "kate" { print $3 }' /etc/shadow)" = 0 ]
```

```solution
chage -d 0 kate
```

## For every new user
New users from now on get passwords that must change every 60 days. Then make the user `newbie`, who should have it.

> PASS_MAX_DAYS in /etc/login.defs; it applies when useradd makes the
> account, not to accounts already there.

```check
awk '$1 == "PASS_MAX_DAYS" { v = $2 } END { exit v != 60 }' /etc/login.defs &&
[ "$(awk -F: '$1 == "newbie" { print $5 }' /etc/shadow)" = 60 ]
```

```solution
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS\t60/' /etc/login.defs
grep -q '^PASS_MAX_DAYS' /etc/login.defs || printf 'PASS_MAX_DAYS\t60\n' >> /etc/login.defs
useradd newbie
```
