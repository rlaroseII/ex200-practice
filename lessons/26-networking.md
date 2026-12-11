---
title: Addresses, names and the hostname
section: Networking
learn: nmcli connection add and modify, IPv4 and IPv6 by hand, hostnamectl, /etc/hosts
lab: clean
---
# Addresses, names and the hostname

Server has a second network card with nothing configured on it; its name
is in `/etc/lab-nic2` (`cat /etc/lab-nic2`). It is on a network of its
own, with no DHCP, so you give it its addresses by hand, as the exam does.
Then a permanent hostname, and a name that resolves without DNS.

> NetworkManager keeps connections (named sets of settings) apart from
> devices (the cards). `nmcli device` lists the cards and which
> connection each has, `nmcli connection show` the connections, `ip -br
> addr` the addresses in use. A connection made with `nmcli connection
> add` is saved in /etc/NetworkManager/system-connections and comes up
> at every boot unless it says `connection.autoconnect no`. `nmtui` does
> the same with menus, if you prefer.

## IPv4 and IPv6, by hand
Make a connection named `lab2` on the second card, with the addresses `10.150.2.10/24` and `fd00:150:2::10/64`, both set by hand (manual), no gateway, and bring it up. Check it yourself: `nmcli connection show --active` lists lab2, and `ip -br addr show DEV` shows both addresses.

> With DEV being the name in /etc/lab-nic2:
>
> ```
> nmcli connection add con-name lab2 type ethernet ifname DEV \
>     ipv4.method manual ipv4.addresses 10.150.2.10/24 \
>     ipv6.method manual ipv6.addresses fd00:150:2::10/64
> nmcli connection up lab2
> ```
>
> The method must be manual for each family you set by hand, or
> NetworkManager tries DHCP and ignores your address. To change one
> later: `nmcli connection modify lab2 ipv4.addresses ...`, then `nmcli
> connection up lab2` again to apply it. A gateway would be
> `ipv4.gateway`, and DNS servers `ipv4.dns`.

```hint
`nmcli connection add` takes a name, a type, the interface and ipv4./ipv6. settings: method manual and the addresses. Then bring it up.
```

```check
# why: the connection lab2 is missing, not manual on the second card, or does not have both addresses up
d=$(cat /etc/lab-nic2)
[ "$(nmcli -g connection.interface-name,ipv4.method,ipv6.method connection show lab2 2>/dev/null | tr '\n' ' ')" = "$d manual manual " ] &&
ip -4 -o addr show dev "$d" | grep -q ' 10\.150\.2\.10/24 ' && ip -6 -o addr show dev "$d" | grep -q ' fd00:150:2::10/64 '
```

```solution
d=$(cat /etc/lab-nic2)
nmcli connection add con-name lab2 type ethernet ifname "$d" ipv4.method manual ipv4.addresses 10.150.2.10/24 \
    ipv6.method manual ipv6.addresses fd00:150:2::10/64 >/dev/null
nmcli connection up lab2 >/dev/null
```

## A hostname
Make server's hostname `rhcsa.lab.example`, for good. Check it yourself: `hostnamectl` shows "Static hostname: rhcsa.lab.example", and `cat /etc/hostname` agrees.

> `hostnamectl hostname rhcsa.lab.example` sets it now and writes
> /etc/hostname, so it lasts. (`hostnamectl set-hostname` is the older
> spelling of the same.) The shell prompt shows the new name from your
> next login.

```hint
`hostnamectl` shows and sets it (it writes /etc/hostname).
```

```check
# why: the hostname is not rhcsa.lab.example, now and in /etc/hostname
[ "$(hostnamectl hostname 2>/dev/null || hostname)" = rhcsa.lab.example ] && [ "$(cat /etc/hostname)" = rhcsa.lab.example ]
```

```solution
hostnamectl hostname rhcsa.lab.example
```

## A name for an address
Make the names `storage.lab.example` and `storage` resolve to `10.150.2.20` on server, without DNS. The hosts file is checked before DNS, so it works even with no DNS server at all. Check it yourself: `getent hosts storage` prints 10.150.2.20 and both names.

> Add a line to `/etc/hosts`: the address, then its names, the full one
> first:
>
> ```
> 10.150.2.20 storage.lab.example storage
> ```
>
> Check with `getent hosts NAME`, which resolves the way programs do
> (through /etc/nsswitch.conf, files first). `dig` and `nslookup` ask
> DNS only and do not read /etc/hosts, so they are the wrong test here.

```hint
Names that need no DNS go in one file in /etc. `getent hosts NAME` looks a name up the way programs do.
```

```check
# why: storage and storage.lab.example do not both resolve to 10.150.2.20
[ "$(getent hosts storage.lab.example | awk '{ print $1 }')" = 10.150.2.20 ] && [ "$(getent hosts storage | awk '{ print $1 }')" = 10.150.2.20 ]
```

```solution
echo '10.150.2.20 storage.lab.example storage' >> /etc/hosts
```

## After a reboot
Reboot server. When it is back, the second card should have both addresses again, and the hostname should still be rhcsa.lab.example. Check it yourself: `ip -br addr` and `hostname`.

> If lab2 did not come up, `nmcli connection show lab2 | grep
> autoconnect` shows whether it is set to start at boot.

```hint
A connection with autoconnect comes back by itself; `nmcli connection show lab2` says if it has it.
```

```check rebooted
# why: server has not rebooted yet, or the addresses or the hostname did not come back
d=$(cat /etc/lab-nic2)
ip -4 -o addr show dev "$d" | grep -q ' 10\.150\.2\.10/24 ' && ip -6 -o addr show dev "$d" | grep -q ' fd00:150:2::10/64 ' &&
[ "$(hostname)" = rhcsa.lab.example ]
```

```solution
systemctl reboot
```
