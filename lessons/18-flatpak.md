---
title: Flatpak
section: Software
learn: flatpak remote-add, install and uninstall, system and user installs
lab: clean
---
# Flatpak

Flatpak is another way to install applications: each app comes from a
Flatpak repository (a remote), runs in a sandbox, and brings its own
libraries in a shared runtime, so it does not depend on the system's. On
the exam the remote is on the exam network; here it is Flathub, so this
lesson needs server to reach the Internet, and the first app's runtime is
a download of several hundred MB.

> Remotes and apps are installed either system-wide (`--system`, the
> default for root, in `/var/lib/flatpak`) or for one user (`--user`, in
> `~/.local/share/flatpak`). A remote added in one place is not seen
> from the other, so add it where the task says.

## A remote
Add Flathub as a system-wide remote named `flathub`, from `https://dl.flathub.org/repo/flathub.flatpakrepo`. The .flatpakrepo file holds the remote's address and its signing key. Check it yourself: `flatpak remotes` lists flathub with "system" beside it.

> ```
> flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
> ```
>
> `--if-not-exists` makes it safe to run twice. `flatpak remotes
> --show-details` shows each remote's URL. `flatpak remote-modify
> --disable NAME` turns one off, and `flatpak remote-delete NAME`
> removes it.

```hint
`flatpak remote-add` takes a name and the URL of a .flatpakrepo file. `flatpak remotes` lists them.
```

```check
# why: there is no system-wide Flatpak remote named flathub
flatpak remotes --system --columns=name 2>/dev/null | grep -qx flathub
```

```solution
flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

## An app
Install one app from it, system-wide: `org.gnome.Calculator`, for example. Flatpak apps are named by reverse domain names. Check it yourself: `flatpak list --app` lists it.

> `flatpak search calculator` finds the name; then:
>
> ```
> flatpak install -y flathub org.gnome.Calculator
> ```
>
> The first install also downloads its runtime (`org.gnome.Platform`),
> so it takes a while. `flatpak info APP` shows which runtime an app
> uses, and `flatpak run APP` starts it (on a desktop).

```hint
`flatpak search` finds an app's id; `flatpak install` takes the remote and the id.
```

```check
# why: no Flatpak app is installed system-wide
flatpak list --system --app --columns=application 2>/dev/null | grep -q .
```

```solution
flatpak install --system -y --noninteractive flathub org.gnome.Calculator >/dev/null
```

## And removed
Uninstall the app, then remove the runtimes that no installed app uses any more. Runtimes stay behind after their apps are gone, taking space. Check it yourself: `flatpak list` shows neither the app nor its runtime.

> `flatpak uninstall -y org.gnome.Calculator`, then `flatpak uninstall
> -y --unused`, which removes every runtime and extension nothing needs.

```hint
`flatpak uninstall` removes an app; one of its options removes runtimes nothing uses.
```

```check
# why: a Flatpak app or runtime is still installed system-wide
[ -z "$(flatpak list --system --app --columns=application 2>/dev/null)" ] &&
[ -z "$(flatpak list --system --runtime --columns=application 2>/dev/null)" ]
```

```solution
flatpak uninstall --system -y --noninteractive --all >/dev/null
```
