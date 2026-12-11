# The one place a release changes. tools/stamp copies each line below into every PKGBUILD that
# starts with the stamp line and has a line of that name; tools/bump rewrites this file.
# Sourced by the tools, never by a PKGBUILD: a PKGBUILD reads the same on its own.

# The version of every package built from the Mars source, and the commit it is built from
pkgver=2026.12.11.9
_commit=5da54a802be5bfff193ef0406085deb8bd1184b0
# sha256 of `git archive --format tar $_commit`, what makepkg checks a git source against
_sum=79200fdd0837ab6c38fb81b48875ac136aea88a9bbb2940715e787869397dc53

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
