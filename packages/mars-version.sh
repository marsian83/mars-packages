# The one place a release changes. tools/stamp copies each line below into every PKGBUILD that
# starts with the stamp line and has a line of that name; tools/bump rewrites this file.
# Sourced by the tools, never by a PKGBUILD: a PKGBUILD reads the same on its own.

# The version of every package built from the Mars source, and the commit it is built from
pkgver=2026.12.16.2
_commit=4330579847c393c2e3f60f6a805936979e650959
# sha256 of `git archive --format tar $_commit`, what makepkg checks a git source against
_sum=263a98387a4acb3f9bad0e0c2488c7f127c9dc33b3e78bb5793d77f8c05f771e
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
