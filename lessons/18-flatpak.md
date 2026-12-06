---
title: Flatpak
section: Software
learn: flatpak remote-add, install and uninstall, system and user installs
lab: clean
---
# Flatpak

Flatpak apps come from a Flatpak repository (a remote), run in a sandbox,
and bring their own libraries (a runtime). On the exam the remote is on
the exam network; here it is Flathub, so this lesson needs server to reach
the Internet, and the app's runtime is a download of several hundred MB.

> Installs are system-wide (`--system`, the default for root, in
> `/var/lib/flatpak`) or per user (`--user`, in `~/.local/share/flatpak`).
> A remote exists in one of those places: add it where the task says.

## A remote
Add Flathub as a system-wide remote named `flathub`: `https://dl.flathub.org/repo/flathub.flatpakrepo`.

> `flatpak remote-add --if-not-exists flathub URL`, then `flatpak remotes`
> (with `--show-details` for the URL). `flatpak remote-modify --disable
> NAME` turns one off; `flatpak remote-delete NAME` removes it.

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
Install one app from it, system-wide: `org.gnome.Calculator`, say.

> `flatpak search calculator`, `flatpak install flathub
> org.gnome.Calculator` (`-y` answers yes), `flatpak list --app`.
> `flatpak info APP` shows its runtime.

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
Uninstall it, and the runtimes nothing uses any more.

> `flatpak uninstall APP`, then `flatpak uninstall --unused`.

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
