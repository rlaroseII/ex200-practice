---
title: Packages and repositories
section: Software
learn: a .repo file, dnf install and remove, a package file, rpm -q
lab: clean
---
# Packages and repositories

Software on RHEL comes as RPM packages, installed with dnf from
repositories. The exam's machines have no Internet: their packages come
from a repository on the exam network, and the task tells you its address.
Here that is infra: a repository at `http://infra.lab.example/repo`, and a
single package file in `http://infra.lab.example/rpms/`. Like the exam's
machines, server starts with no repositories enabled, so `dnf repolist`
shows none and nothing can be installed until you add one.

> A repository is a folder of packages plus a `repodata/` folder listing
> them (made by `createrepo_c`). dnf learns of a repository from a file
> in `/etc/yum.repos.d/` whose name ends in `.repo`. `dnf config-manager
> addrepo --from-repofile=URL`, or `--set=baseurl=URL`, writes one for
> you, but writing the file by hand is as quick and always works.

## A repository from infra
Make dnf use the repository at `http://infra.lab.example/repo`, with the id `labrepo`, and with signature checking turned off (its packages are not signed with a key server has). Check it yourself: `dnf repolist` lists labrepo, and `dnf repoinfo labrepo` shows a package count.

> Write `/etc/yum.repos.d/labrepo.repo`:
>
> ```
> [labrepo]
> name=Lab repository
> baseurl=http://infra.lab.example/repo
> enabled=1
> gpgcheck=0
> ```
>
> The id is the name in brackets. `baseurl` must point at the folder
> that holds `repodata/`; a wrong one shows as an error when dnf reads
> it. On the exam, if the task gives a key, use `gpgcheck=1` and
> `gpgkey=URL` instead.

```hint
dnf reads `*.repo` files in `/etc/yum.repos.d/`: a [section] with an id, a name, a baseurl, and whether to check signatures.
```

```check
# why: dnf has no enabled repository labrepo that offers zsh
dnf -q repolist --enabled 2>/dev/null | grep -q '^labrepo[[:space:]]' &&
dnf -q --disablerepo='*' --enablerepo=labrepo repoquery zsh 2>/dev/null | grep -q '^zsh'
```

```solution
printf '[labrepo]\nname=Lab repository\nbaseurl=http://infra.lab.example/repo\nenabled=1\ngpgcheck=0\n' > /etc/yum.repos.d/labrepo.repo
```

## A package from it
Install the package `zsh` from the new repository. This proves the repository works. Check it yourself: `rpm -q zsh` prints its name and version.

> `dnf install zsh` (add `-y` to skip the question). `dnf search WORD`
> finds packages by name and summary, `dnf info NAME` describes one, and
> `dnf provides /usr/bin/zsh` finds which package holds a file.

```hint
`dnf install`. `dnf repolist` shows the repositories dnf knows.
```

```check
# why: zsh is not installed
rpm -q zsh >/dev/null
```

```solution
dnf -y -q install zsh
```

## A package from a file
Download the package in `http://infra.lab.example/rpms/` (the only file there) and install it from the file, with dnf, so that any dependencies it needs come from the repositories. Sometimes a vendor gives you an .rpm file rather than a repository. Check it yourself: `rpm -q` with the package's name.

> List the folder to learn the file's name (`curl
> http://infra.lab.example/rpms/`), then:
>
> ```
> curl -O http://infra.lab.example/rpms/NAME.rpm
> dnf install ./NAME.rpm
> ```
>
> The `./` tells dnf it is a file, not a package name. `rpm -i` would
> install it too, but cannot fetch dependencies. `rpm -qip FILE` says
> what a package file is before you install it, and `rpm -qf
> /usr/bin/tree` which installed package owns a file.

```hint
curl (or a browser on the exam) fetches the file; `dnf install` takes a file too, given with a path (./NAME.rpm).
```

```check
# why: tree is not installed, or was not installed from a package file
rpm -q tree >/dev/null && dnf -q info --installed tree 2>/dev/null | grep -Eiq '^(from repo|from_repo).*(@commandline|commandline)'
```

```solution
cd /tmp
f=$(curl -s http://infra.lab.example/rpms/ | grep -o 'tree-[^"<>]*\.rpm' | head -n 1)
curl -s -O "http://infra.lab.example/rpms/$f"
dnf -y -q install "./$f"
```

## Gone again
Remove the package `zsh`. Check it yourself: `rpm -q zsh` says it is not installed.

> `dnf remove zsh` removes it, and any packages that were installed only
> because it needed them. `dnf history` lists every transaction, and
> `dnf history undo N` takes transaction N back.

```hint
dnf's opposite of install. `dnf history` lists what was done.
```

```check
# why: zsh is still installed
! rpm -q zsh >/dev/null 2>&1
```

```solution
dnf -y -q remove zsh
```
