# The one place a release changes. tools/stamp copies each line below into every PKGBUILD that
# starts with the stamp line and has a line of that name; tools/bump rewrites this file.
# Sourced by the tools, never by a PKGBUILD: a PKGBUILD reads the same on its own.

# The version of every package built from the Mars source, and the commit it is built from
pkgver=2026.12.24.3
_commit=603250dad8041cda8a25b4d0d731a90ee1c9efb3
# sha256 of `git archive --format tar $_commit`, what makepkg checks a git source against
_sum=c615b877005d51c914fbb97157766dc7a6e6ffc891a80323720cb66401ab044e
# The last release whose tag says "Urgent: yes", or nothing. mars-system provides it as
# mars-urgent=VERSION, and a machine older than it is told of the update at once
_urgent=

# Arch packages whose private interfaces Mars builds against, exactly as the mars-snapshot day
# has them (tools/bump reads them from that day; tools/build refuses a mismatch).
# Qt without its pkgrel: a rebuild of the same Qt keeps the private API.
_qt=6.12.1
_hyprland=0.57.2-5
_aquamarine=0.16.0-2
_hyprutils=0.14.5-1
_hyprlang=0.6.8-5
_hyprgraphics=0.8.0-1
_hyprcursor=0.1.14-1
