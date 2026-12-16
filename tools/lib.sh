# Helpers the tools share; sourced, not run.

sha256() { sha256sum "$1" | cut -d' ' -f1; }

# FILENAME SHA256SUM NAME VERSION, one line for each package a database lists; nothing for a
# database that doesn't exist yet. Call it as var=$(listing DB), so a database that can't be read
# stops the run.
listing() {
  [ -f "$1" ] || return 0
  local entries
  entries=$(bsdtar -xOf "$1") || { echo "can't read the database $1" >&2; return 1; }
  awk '
    $0 == "%FILENAME%" && file != "" { print file, sha256, package, version }
    previous == "%FILENAME%" { file = $0 } previous == "%SHA256SUM%" { sha256 = $0 }
    previous == "%NAME%" { package = $0 } previous == "%VERSION%" { version = $0 }
    { previous = $0 }
    END { if (file != "") print file, sha256, package, version }' <<<"$entries"
}

# The Mars source every Mars package is built from, at the commit packages/mars-version.sh names
mars_url=https://github.com/marsian83/mars.git
# The first line of a PKGBUILD that tools/stamp keeps in step with packages/mars-version.sh
stamp_line='# Stamped by tools/stamp from packages/mars-version.sh'
# Every package, each after the ones it needs installed to build (its Mars dependencies)
build_order=(
  mars-keyring mars-mirrorlist mars-snapshot
  geist-font zen-browser-bin fetch-git libfprint-egismoc-sdcp
  mars-system mars-hw mars-plymouth mars-undo mars-mount mars-nightlight mars-qt-theme mars-shell
  mars-shell-send mars-gio-launch mars-hypr-plugins mars-desktop
  mars-inbox mars-link mars-camera mars-camera-intel mars-dictate
  mars
)
# Packages with a version of their own that are compiled against Arch's libraries: tools/nightly
# builds them again, with the next pkgrel, when the day of Arch moves
arch_bound=(libfprint-egismoc-sdcp)
# The pins in packages/mars-version.sh, each with the Arch package it pins. _qt has no pkgrel:
# it pins every Qt module the shell uses private parts of, all versioned together.
pins=(_qt:qt6-base _hyprland:hyprland _aquamarine:aquamarine _hyprutils:hyprutils
  _hyprlang:hyprlang _hyprgraphics:hyprgraphics _hyprcursor:hyprcursor)

# snapshot_day REPO: the YYYY/MM/DD that mars-snapshot's pkgver names
snapshot_day() {
  sed -n 's/^pkgver=\([0-9]\{4\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)$/\1\/\2\/\3/p' "$1/packages/mars-snapshot/PKGBUILD"
}

# db_version NAME DB...: NAME's VERSION-PKGREL in the first sync database that has it
db_version() {
  local name=$1 db
  shift
  for db in "$@"; do
    bsdtar -tf "$db" | awk -v n="$name" '
      /\/$/ {
        sub(/\/$/, ""); i = split($0, p, "-"); if (i < 3) next
        name = p[1]; for (j = 2; j <= i - 2; j++) name = name "-" p[j]
        if (name == n) { print p[i - 1] "-" p[i]; exit }
      }' | grep . && return 0
  done
  return 1
}

# pin_value KEY VERSION: what packages/mars-version.sh holds for a pin, from the day's VERSION-PKGREL
pin_value() {
  case $1 in
    _qt) echo "${2%-*}" ;;
    *) echo "$2" ;;
  esac
}

# stamped VERSIONS PKGBUILD: PKGBUILD with each NAME= line VERSIONS has replaced by its value there
stamped() {
  awk '
    NR == FNR { if (match($0, /^[A-Za-z_][A-Za-z0-9_]*=/)) val[substr($0, 1, RLENGTH - 1)] = substr($0, RLENGTH + 1); next }
    match($0, /^[A-Za-z_][A-Za-z0-9_]*=/) && (substr($0, 1, RLENGTH - 1) in val) { print substr($0, 1, RLENGTH) val[substr($0, 1, RLENGTH - 1)]; next }
    { print }' "$1" "$2"
}

# fetch_install_scripts REPO STATE COMMIT: an install script the Mars source keeps
# (_install_from=PATH in a PKGBUILD) is copied from the commit next to its PKGBUILD, where makepkg
# looks for it, even only to print the package's name
fetch_install_scripts() {
  local folder install_from mirror=$2/sources/mars
  for folder in "${build_order[@]}"; do
    install_from=$(sed -n 's/^_install_from=//p' "$1/packages/$folder/PKGBUILD")
    [ -n "$install_from" ] || continue
    [ -d "$mirror" ] || git clone --mirror "$mars_url" "$mirror"
    git --git-dir="$mirror" cat-file -e "$3^{commit}" 2>/dev/null || git --git-dir="$mirror" fetch --all -p
    git --git-dir="$mirror" show "$3:$install_from" >"$1/packages/$folder/$folder.install"
  done
}
