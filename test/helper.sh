for bin in lsrc mkrc rcup rcdn; do
  chmod +x "$TESTDIR/../bin"/$bin
done

export HOME="$PWD"
export PATH="$TESTDIR/../bin:$PATH"
export RCRC="$HOME/.rcrc"
export RCM_LIB="$TESTDIR/../share"

mkdir .dotfiles

hostname() {
  if [ -n "$HOSTNAME" ]; then
    echo "$HOSTNAME"
  else
    command hostname | sed -e 's/\..*//'
  fi
}

assert() {
  local msg="$1"; shift

  test "$@" || echo "Failed assertion: $msg"

  return 0
}

refute() {
  local msg="$1"; shift

  test "$@" && echo "Failed assertion: $msg"

  return 0
}

resolved_path() {
  perl -MCwd=realpath -e 'print realpath($ARGV[0]), "\n"' -- "$1"
}

assert_linked() {
  local from="$1" to="$2"
  local resolved="$(resolved_path "$from")"

  assert "$from should be a symlink" -h "$from"
  assert "$from should resolve to $to, resolved to $resolved" "$resolved" = "$to"
}
