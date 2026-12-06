---
title: Packages and repositories
section: Software
learn: a .repo file, dnf install and remove, a package file, rpm -q
lab: clean
---
# Packages and repositories

The exam's machines have no Internet: their packages come from a
repository on the exam network, and the task says where. Here that is
infra: a repository at `http://infra.lab.example/repo`, and a package file
in `http://infra.lab.example/rpms/`. Like the exam's, server starts with
no repositories enabled: `dnf repolist` shows none.

> A repository is a folder of packages plus `repodata/` (made by
> `createrepo_c`). dnf learns of it from a file in `/etc/yum.repos.d/`
> ending in `.repo`. `dnf config-manager addrepo --from-repofile=URL` or
> `--set=baseurl=URL` makes one, but writing it by hand is as quick and
> always works.

## A repository from infra
Make dnf use the repository at `http://infra.lab.example/repo`, with the id `labrepo`, without checking signatures (its packages are not signed by a key you have).

> ```
> [labrepo]
> name=Lab repository
> baseurl=http://infra.lab.example/repo
> enabled=1
> gpgcheck=0
> ```
> in `/etc/yum.repos.d/labrepo.repo`. `dnf repolist` lists it;
> `dnf repoinfo labrepo` shows whether dnf can read it.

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
Install `zsh`.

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
Download `http://infra.lab.example/rpms/` 's package (the only file there) and install it from the file, with dnf (so its dependencies come from the repositories).

> `curl -O http://infra.lab.example/rpms/NAME.rpm`, then
> `dnf install ./NAME.rpm`: the `./` tells dnf it is a file. `rpm -qip
> FILE` says what a package file is before you install it; `rpm -qf
> /usr/bin/tree` which package owns a file.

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
Remove `zsh`.

> `dnf remove zsh`; `dnf history` lists what was done, and `dnf history
> undo N` takes a transaction back.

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
