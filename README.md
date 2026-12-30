<div align="center">

<img src="https://raw.githubusercontent.com/marsian83/mars/main/mars/.local/share/mars/brand/mars-mark.svg" width="80" alt="The Mars mark: a rust-coloured planet">

# Mars packages

**The pacman repositories Mars installs from, and the recipes and tools that build and sign them.**

[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-f47a4d)](LICENSE)
![pacman](https://img.shields.io/badge/repo-pacman-1793d1)
![Signed](https://img.shields.io/badge/packages-signed-3fb950)

Part of [Mars](https://github.com/marsian83/mars) · Website at [getmars.dev](https://getmars.dev)

[Repositories](#repositories) · [Packages](#packages) · [How it's built](#how-its-built) · [Using it on Arch](#using-it-on-arch-linux)

</div>

This repository says which commit of Mars each package is built from, and how it's built and signed.

## Repositories

| Repository | What it holds |
|---|---|
| `[mars]` | Released packages. Every Mars machine uses it. |
| `[mars-testing]` | The next release, before it moves to `[mars]`. |

Both are served from this repository's GitHub releases. A package reaches `[mars]` as the very file, with the very signature, that was tested in `[mars-testing]`. Nothing is rebuilt or signed again on the way, and older versions stay downloadable.

## Packages

| Package | What's in it |
|---|---|
| `mars` | The whole desktop: every package below that isn't optional, and the Arch packages Mars uses |
| `mars-shell` | The shell: `mars-core`, the system daemon, and `mars-ui`, the interface |
| `mars-desktop` | Hyprland settings, the theme, scripts, user units, desktop entries and defaults |
| `mars-system` | Root helpers, system units, polkit, udev, tmpfiles, sysusers and pacman hooks |
| `mars-hypr-plugins` | The Hyprland plugins, built for exactly one Hyprland |
| `mars-undo` | A Btrfs snapshot before every update. A system that fails to boot three times goes back to it |
| `mars-qt-theme` | Qt apps take the theme's colours and fonts |
| `mars-plymouth` | The boot splash and the disk passphrase prompt |
| `mars-nightlight` | The night light |
| `mars-mount` | Drives and network shares for Files |
| `mars-gio-launch` | Starts GLib apps through `mars-core`, each in its own scope |
| `mars-shell-send` | How keys and scripts reach the running shell |
| `mars-inbox` | Inbox for WhatsApp, Telegram, Slack and Gmail |
| `mars-link` | The phone and tablet link |
| `mars-camera` | The camera service |
| `mars-dictate` | Hold-to-talk dictation. Its speech models download only when it's turned on |
| `mars-keyring` | The keys that sign these repositories |
| `mars-mirrorlist` | Where the repositories are served from |
| `mars-snapshot` | The day of Arch Linux that Mars was last tested against |

Optional packages, which the Store can add or remove:

| Package | What's in it |
|---|---|
| `mars-camera-intel` | Intel's camera stack for Lunar Lake laptops |
| `mars-ext-*` | Extensions, one package each: Claude Code sessions in the bar, and settings pages for Galaxy Buds, Sony, Bose, Soundcore, Nothing, Huawei and Marshall audio and for PlayStation controllers in the Bluetooth panel |
| `libfprint-egismoc-sdcp` | libfprint for Egis match-on-chip fingerprint readers that stock libfprint can't drive. Settings > Drivers offers it on a machine that has one |

`mars-hw-*` are hardware fixes, each put only on the machines it is for. One brings drivers that
are built on the machine: `mars-camera-dkms`, the camera of the Samsung Galaxy Book5 Pro 14.

`otf-geist`, `zen-browser-bin`, `fetch-git` and `yay` come from the AUR and are rebuilt here with their sources pinned.

## How it's built

**One commit, one version.** Every package made from the Mars source is built from the same commit and carries the same version, and each depends on exactly that version of the Mars packages it needs, so pacman always moves them together. The commit, the version and the Arch packages Mars is pinned to live in one file, [packages/mars-version.sh](packages/mars-version.sh).

**Urgent releases.** A release whose tag says `Urgent: yes` is told to people at once instead of at their next weekly notification. `tools/bump` reads it from the tags of the Mars source, and `mars-system` provides the last one as `mars-urgent=VERSION`.

**Arch Linux at a fixed day.** Mars machines install Arch's own packages from the [Arch Linux Archive](https://archive.archlinux.org) as it was on one day, the one `mars-snapshot` names, not whatever the live mirrors have now. When the archive keeps dropping a download, Arch's own mirror is asked for that same version. Arch's package lists of that day are published beside Mars's own, so a plain `pacman -Syu` always reads the two that belong together. Hyprland, its libraries and its plugins have no stable interface between versions, so every Mars package is built and tested against exactly what a machine will have. The day moves forward only after Mars has been built and tested on the later one, and an update never moves a package backwards.

**Clean builds.** Each package is built in a clean chroot holding Arch as of that day, and every source is pinned by commit hash.

**Signing.**

- Packages and both package databases are signed, and Mars sets pacman to require it (`SigLevel = Required`).
- Before a repository is published, `tools/verify` checks it more strictly than pacman does: every signature must come from a `mars-keyring` signing subkey, never the primary key, and every package must match its checksum.
- The primary key stays offline and only certifies. The build machine holds one signing subkey, which expires. A standby subkey waits offline for the day the active one has to be replaced.
- A new or revoked key reaches machines as a new `mars-keyring`. The full story is in [SECURITY.md](SECURITY.md).

Primary key: `82A0 9AC0 259A 616A C1F9  4A48 C313 1838 D5E7 CCAE`, in [packages/mars-keyring/mars.gpg](packages/mars-keyring/mars.gpg)

## Using it on Arch Linux

Mars sets all of this up when it installs. To add the repository to another Arch system:

```sh
curl -fLO https://raw.githubusercontent.com/marsian83/mars-packages/main/packages/mars-keyring/mars.gpg
sudo pacman-key --add mars.gpg
sudo pacman-key --lsign-key 82A09AC0259A616AC1F94A48C3131838D5E7CCAE
sudo pacman -U https://github.com/marsian83/mars-packages/releases/download/mars/mars-keyring-VERSION-any.pkg.tar.zst \
  https://github.com/marsian83/mars-packages/releases/download/mars/mars-mirrorlist-VERSION-any.pkg.tar.zst
```

Then add this above `[core]` in `/etc/pacman.conf`:

```ini
[mars]
SigLevel = Required
Include = /etc/pacman.d/mars-mirrorlist
```

The packages are built against Arch as of the `mars-snapshot` day, so a system that follows the live mirrors may need to rebuild them.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE). Each package states its own license in its PKGBUILD.
