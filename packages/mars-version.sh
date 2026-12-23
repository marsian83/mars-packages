# The one place a release changes. tools/stamp copies each line below into every PKGBUILD that
# starts with the stamp line and has a line of that name; tools/bump rewrites this file.
# Sourced by the tools, never by a PKGBUILD: a PKGBUILD reads the same on its own.

# The version of every package built from the Mars source, and the commit it is built from
pkgver=2026.12.22.1
_commit=77a5492bd63f24332cd51cfbef4d97d5561fd499
# sha256 of `git archive --format tar $_commit`, what makepkg checks a git source against
_sum=6347bd3aa47f0b3e33c5a61b69b9f4489a796a436bcdfb780ee5dd774ae6c598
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
