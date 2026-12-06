---
title: Addresses, names and the hostname
section: Networking
learn: nmcli connection add and modify, IPv4 and IPv6 by hand, hostnamectl, /etc/hosts
lab: clean
---
# Addresses, names and the hostname

server has a second network card with nothing on it; its name is in
`/etc/lab-nic2` (`cat /etc/lab-nic2`). It is on a network of its own, with
no DHCP: you give it addresses by hand, as the exam does.

> NetworkManager keeps connections (settings) apart from devices (cards).
> `nmcli device`, `nmcli connection show`, `ip -br addr`. A connection
> made with `nmcli connection add` is saved in
> /etc/NetworkManager/system-connections and comes up at boot unless
> `connection.autoconnect no`. `nmtui` does the same with menus.

## IPv4 and IPv6, by hand
Make a connection named `lab2` on the second card, with the addresses `10.150.2.10/24` and `fd00:150:2::10/64`, no gateway, both set by hand, and up.

> ```
> nmcli connection add con-name lab2 type ethernet ifname DEV \
>     ipv4.method manual ipv4.addresses 10.150.2.10/24 \
>     ipv6.method manual ipv6.addresses fd00:150:2::10/64
> nmcli connection up lab2
> ```
> To change one later: `nmcli connection modify lab2 ipv4.addresses
> ...` and `up` again.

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
Make server's hostname `rhcsa.lab.example`, for good.

> `hostnamectl hostname rhcsa.lab.example` (it writes /etc/hostname).
> The prompt shows it at your next login.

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
Make the names `storage.lab.example` and `storage` resolve to `10.150.2.20` on server, without DNS.

> `/etc/hosts`: `10.150.2.20 storage.lab.example storage`.
> `getent hosts storage` asks the way programs do (through
> /etc/nsswitch.conf); `dig` and `nslookup` ask DNS only and miss
> /etc/hosts. The DNS servers themselves: `ipv4.dns` on a connection.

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
Reboot server. When it is back, the second card has both addresses and the hostname is still rhcsa.lab.example.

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
