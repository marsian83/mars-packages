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
