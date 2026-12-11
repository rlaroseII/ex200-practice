---
title: Password aging
section: Users and groups
learn: chage for one user, login.defs for every new one
lab: clean
---
# Password aging

Password aging decides how long a password may be used, and when an
account stops working altogether. `chage` changes it for one account that
exists; `/etc/login.defs` holds the defaults that every account made
afterwards receives. The exam asks for both, and graders check the exact
numbers in /etc/shadow.

## Every 90 days
Make the user `kate`, and set her password to be changed at least every 90 days (a maximum password age of 90). Check it yourself: `chage -l kate` shows "Maximum number of days between password change : 90".

> `chage -l NAME` lists an account's aging settings in words, and is the
> quickest way to see which option sets what. The options:
>
> - `-M DAYS`: the maximum age; after that the password must be
>   changed.
> - `-m DAYS`: the minimum age, before which it may not be changed
>   again.
> - `-W DAYS`: how many days of warning before it expires.
> - `-I DAYS`: how long after it expires the account still works.
>
> So: `useradd kate`, then `chage -M 90 kate`.

```hint
Password aging is `chage`. `chage -l NAME` lists the settings and names each one.
```

```check
# why: kate is missing, or her maximum password age is not 90 days
[ "$(awk -F: '$1 == "kate" { print $5 }' /etc/shadow)" = 90 ]
```

```solution
useradd kate
chage -M 90 kate
```

## An account that ends
Make `kate`'s whole account expire on 2027-12-31: after that date she cannot log in at all, whatever her password. This is how a contractor's access is given an end date. Check it yourself: `chage -l kate` shows "Account expires : Dec 31, 2027".

> `chage -E YYYY-MM-DD NAME` sets the account's expiry date (`-E -1`
> removes it). This is separate from the password's age: an expired
> password can be changed at login, an expired account cannot be used.
>
> In /etc/shadow the date is kept as a number of days since 1970-01-01,
> which is why `chage -l` is the readable way to check it.

```hint
chage sets the account's expiry date (as YYYY-MM-DD) with its own option, apart from the password's.
```

```check
# why: kate's account does not expire on 2027-12-31
[ "$(awk -F: '$1 == "kate" { print $8 }' /etc/shadow)" = "$(( $(date -ud 2027-12-31 +%s) / 86400 ))" ]
```

```solution
chage -E 2027-12-31 kate
```

## A change at the next login
Make `kate` change her password the next time she logs in. Admins do this after setting a temporary password, so that only the user knows the real one. Check it yourself: `chage -l kate` shows "Last password change : password must be changed".

> The trick is the date of the last change: set it to day 0 (1970) and
> the password is long overdue, so the system insists on a new one at
> login. `chage -d 0 kate` does it, and so does `passwd -e kate`
> (expire).

```hint
A password last changed on day 0 must be changed at once. chage, or one option of `passwd`.
```

```check
# why: kate is not made to change her password at her next login
[ "$(awk -F: '$1 == "kate" { print $3 }' /etc/shadow)" = 0 ]
```

```solution
chage -d 0 kate
```

## For every new user
Make every user created from now on get a password that must change every 60 days, then make the user `newbie`, who should have it. The defaults apply only when an account is made, which is why the order matters. Check it yourself: `chage -l newbie` shows 60 as the maximum.

> `/etc/login.defs` holds the defaults `useradd` uses: `PASS_MAX_DAYS`,
> `PASS_MIN_DAYS`, `PASS_WARN_AGE`, the UID ranges, whether to make a
> home folder. Edit the `PASS_MAX_DAYS` line (usually there already, set
> to 99999), then make the user.
>
> Changing login.defs does not touch accounts that already exist: kate
> keeps her 90. For those, use `chage` on each.

```hint
The defaults for new users' aging are in `/etc/login.defs`. Change it, then make the user: it only applies to users made after.
```

```check
# why: login.defs does not give new users 60 days, or newbie was made before that (or not at all)
awk '$1 == "PASS_MAX_DAYS" { v = $2 } END { exit v != 60 }' /etc/login.defs &&
[ "$(awk -F: '$1 == "newbie" { print $5 }' /etc/shadow)" = 60 ]
```

```solution
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS\t60/' /etc/login.defs
grep -q '^PASS_MAX_DAYS' /etc/login.defs || printf 'PASS_MAX_DAYS\t60\n' >> /etc/login.defs
useradd newbie
```
