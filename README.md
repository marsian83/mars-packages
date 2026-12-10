# Mars Linux packages

The build recipes (PKGBUILDs) and release tools for the pacman repositories that Mars Linux
installs from. Mars itself is developed in [marsian83/mars](https://github.com/marsian83/mars);
this repository says which commit of it each package is built from, and how.

## Repositories

| Repository | What it holds |
|---|---|
| `[mars]` | Released packages. Every Mars Linux machine uses it. |
| `[mars-testing]` | The next release, before it is promoted to `[mars]`. |

Both are served from this repository's GitHub releases, through the server list in
`mars-mirrorlist`. A package that reaches `[mars]` is the same file, with the same signature,
that was tested in `[mars-testing]`: promoting doesn't rebuild or re-sign it, and `[mars]` takes no other
packages. Earlier versions stay downloadable.

## Packages

| Package | Contents |
|---|---|
| `mars` | All of Mars: every package below that isn't optional, and the Arch packages Mars uses |
| `mars-keyring` | The keys that sign these repositories, for `pacman-key` |
| `mars-mirrorlist` | `/etc/pacman.d/mars-mirrorlist`: where the repositories are served from |
| `mars-snapshot` | `/etc/pacman.d/mars-snapshot`: the day of Arch Linux that Mars was last tested against |
| `mars-shell` | The desktop shell: `mars-core` (system daemon) and `mars-ui` (interface) |
| `mars-desktop` | The desktop's files: Hyprland settings, theme, scripts, user units, desktop entries, defaults |
| `mars-system` | The system side: root helpers, system units, polkit, udev, tmpfiles, sysusers, pacman hooks |
| `mars-hypr-plugins` | The Hyprland plugins, and `mars-caret`; built for exactly one Hyprland |
| `mars-nightlight` | The night light |
| `mars-gio-launch` | Launches GLib apps through `mars-core` |
| `mars-mount` | Mounts drives and network shares for the file explorer |
| `mars-shell-send` | The quick way for keys and scripts to talk to the running shell |
| `mars-undo` | Undo the last update: a btrfs snapshot before each update; a boot that fails three times goes back to it |
| `mars-inbox` | Optional: the Inbox (WhatsApp, Telegram, Slack, Gmail) |
| `mars-link` | Optional: phones and tablets (files, clipboard, sound, camera, a second screen) |
| `mars-camera` | Optional: the camera daemon |
| `mars-camera-intel` | Optional: Intel's camera stack for Lunar Lake (IPU7), as Intel publishes its libraries |
| `mars-dictate` | Optional: hold-to-talk dictation (its models are fetched per account when turned on) |
| `otf-geist`, `zen-browser-bin`, `fetch-git` | From the AUR (`geist-font`, `zen-browser-bin`, `fetch-git`), rebuilt here with their sources pinned |

Every package built from the Mars source is built from the same commit and has the same version,
and each depends on exactly that version of the Mars packages it works with, so pacman moves
them together. That commit and version, and the Arch versions Mars is pinned to (Qt for the
shell, Hyprland and its libraries for the plugins), are in one file,
[packages/mars-version.sh](packages/mars-version.sh): `tools/bump` changes it and `tools/stamp`
copies it into the PKGBUILDs.

## Arch Linux at a fixed day

Mars machines install Arch Linux's own packages from the
[Arch Linux Archive](https://archive.archlinux.org) as it was on one day, the one
`mars-snapshot` names, instead of from the live mirrors. Hyprland and the libraries it is built
with (aquamarine, hyprutils, hyprlang, hyprgraphics) have no stable interface between versions,
and neither do its plugins, so every Mars package is built and tested against exactly the
packages a machine will have. A new `mars-snapshot` moves that day forward only after Mars has
been built and tested on the later one. An update (`pacman -Syu`) never moves a package
backwards, so a machine can't be sent back to an older day.

## How packages are built and signed

- Each package is built in a clean chroot (devtools' `makechrootpkg`) holding Arch's packages
  as of the `mars-snapshot` day: `tools/build`.
- Sources are pinned by commit hash, so a recipe names exactly one version of the code.
- Packages, the package database and the files database are all signed, and Mars sets pacman
  to require all three (`SigLevel = Required`). Before a repository is published,
  `tools/verify` checks it more strictly than pacman does: every signature must come from a
  `mars-keyring` subkey (never the primary key), and every package must match its checksum.
- The key is an offline primary key that does nothing but certify. Its signing subkey expires
  and is the only key on the build machine; a standby signing subkey stays offline for the
  day the active one has to be replaced (see [SECURITY.md](SECURITY.md)). The primary key has
  an encrypted offline backup and a revocation certificate.
- A new or revoked key reaches machines as a new `mars-keyring`, like Arch's own keyring.

Signing key (the primary, which certifies the signing subkeys):
`82A0 9AC0 259A 616A C1F9  4A48 C313 1838 D5E7 CCAE`, in
[packages/mars-keyring/mars.gpg](packages/mars-keyring/mars.gpg).

## Using the repository on Arch Linux

Mars Linux sets this up on install. On another Arch Linux system:

```sh
curl -fLO https://raw.githubusercontent.com/marsian83/mars-packages/main/packages/mars-keyring/mars.gpg
sudo pacman-key --add mars.gpg
sudo pacman-key --lsign-key 82A09AC0259A616AC1F94A48C3131838D5E7CCAE
sudo pacman -U https://github.com/marsian83/mars-packages/releases/download/mars/mars-keyring-VERSION-any.pkg.tar.zst \
  https://github.com/marsian83/mars-packages/releases/download/mars/mars-mirrorlist-VERSION-any.pkg.tar.zst
```

then add above `[core]` in `/etc/pacman.conf`:

```ini
[mars]
SigLevel = Required
Include = /etc/pacman.d/mars-mirrorlist
```

Mars packages are built against Arch as of the `mars-snapshot` day, so on a system that follows
the live mirrors they may need rebuilding.

## Layout

```
packages/<name>/     one folder per package: its PKGBUILD and the files it installs
packages/mars-version.sh  the Mars commit, version and pins every Mars package is built with
tools/bump           point mars-version.sh at a new commit and version, and read the pins
tools/stamp          copy mars-version.sh into the PKGBUILDs (--check: only say if they differ)
tools/build          build packages in a clean chroot of the pinned Arch day
tools/add            sign packages (or keep their signatures) and add them to a repository folder
tools/verify         check every signature in a repository folder against mars-keyring
tools/upload         publish a repository folder as its GitHub release
tools/ceremony       make the signing key (once, by its holder, with a Ledger)
tools/ledger-reader  let gpg reach a Ledger's OpenPGP app through pcscd
```

## Releasing

```sh
tools/bump COMMIT          # the Mars commit to release; the pins from the mars-snapshot day
tools/build all            # every package, in dependency order
tools/add ~/repo/mars-testing out/mars-shell-2026.12.07-1-x86_64.pkg.tar.zst
tools/upload ~/repo/mars-testing
# once tested: the same file and signature, promoted
tools/add ~/repo/mars ~/repo/mars-testing/mars-shell-2026.12.07-1-x86_64.pkg.tar.zst
tools/upload ~/repo/mars
```

## License

GPL-3.0-or-later, see [LICENSE](LICENSE). Each package states its own license in its PKGBUILD.
