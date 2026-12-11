# Report the outermost symlink below the destination root.
destination_symlink_parent() (
  root="${2:-$DEST_DIR}"
  relative="${1#"$root"/}"
  parent="$root"

  while [ "${relative#*/}" != "$relative" ]; do
    parent="$parent/${relative%%/*}"
    if [ -L "$parent" ]; then
      printf '%s\n' "$parent"
      return
    fi
    relative="${relative#*/}"
  done
)

# A selected source can be inside the install tree. Never replace its own
# directory entry, or recursively remove a directory containing that source.
reject_source_overlap() (
  src="$1"
  dest="$2"

  if [ -L "$dest" ]; then
    # A normal installed link resolves to its source but has its own entry.
    [ "${src##*/}" = "${dest##*/}" ] &&
      [ "${src%/*}" -ef "${dest%/*}" ] || return 0
  elif [ ! "$src" -ef "$dest" ]; then
    [ -d "$dest" ] || return 0
    src_parent=$(cd -P -- "${src%/*}" && pwd -P) || return 1
    dest_dir=$(cd -P -- "$dest" && pwd -P) || return 1
    case "$src_parent/" in
      "$dest_dir/"*) ;;
      *) return 0 ;;
    esac
  fi
  printf '%s\n' "rcm: destination overlaps its source: $dest" >&2
  return 1
)

check_install_paths() {
  if [ ! -e "$1" ]; then
    printf '%s\n' "rcup: source is missing: $1" >&2
    return 1
  fi
  symlink_parent=$(destination_symlink_parent "$2") || return 1
  if [ -n "$symlink_parent" ]; then
    printf '%s\n' "rcup: destination has a symlinked parent: $symlink_parent" >&2
    return 1
  fi
  reject_source_overlap "$1" "$2"
}
