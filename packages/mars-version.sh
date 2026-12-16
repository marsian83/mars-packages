# The one place a release changes. tools/stamp copies each line below into every PKGBUILD that
# starts with the stamp line and has a line of that name; tools/bump rewrites this file.
# Sourced by the tools, never by a PKGBUILD: a PKGBUILD reads the same on its own.

# The version of every package built from the Mars source, and the commit it is built from
pkgver=2026.12.16
_commit=53793114226cac25fcd5671f44586918f86d63d6
# sha256 of `git archive --format tar $_commit`, what makepkg checks a git source against
_sum=f4606ce3293b959da04a18699fb6f9d91e7284378b94202cb5b83fc803014e70
# The last release whose tag says "Urgent: yes", or nothing. mars-system provides it as
# mars-urgent=VERSION, and a machine older than it is told of the update at once
_urgent=

# Arch packages whose private interfaces Mars builds against, exactly as the mars-snapshot day
# has them (tools/bump reads them from that day; tools/build refuses a mismatch).
# Qt without its pkgrel: a rebuild of the same Qt keeps the private API.
_qt=6.12.1
_hyprland=0.57.2-3
_aquamarine=0.16.0-1
_hyprutils=0.14.4-1
_hyprlang=0.6.8-5
_hyprgraphics=0.8.0-1
_hyprcursor=0.1.14-1
