  $ . "$TESTDIR/helper.sh"

Report new symlinks, but stay silent when they are already correct

  $ echo example > .dotfiles/example
  $ rcup example
  '*/.dotfiles/example' -> '*/.example' (glob)
  $ assert_linked "$HOME/.example" "$HOME/.dotfiles/example"
  $ rcup example

Report copies installed with -C

  $ echo copied > .dotfiles/copied
  $ rcup -C copied
  '*/.dotfiles/copied' -> '*/.copied' (glob)
  $ refute 'should be a copy' -h .copied
  $ cat .copied
  copied

-C replaces an identical symlink with a copy

  $ echo transition > .dotfiles/transition
  $ rcup -q transition
  $ assert_linked "$HOME/.transition" "$HOME/.dotfiles/transition"
  $ rcup -C transition
  '*/.dotfiles/transition' -> '*/.transition' (glob)
  $ refute ' -C should replace symlink with copy' -h .transition
  $ cat .transition
  transition

-C replaces even identical copies

  $ rcup -C copied
  '*/.dotfiles/copied' -> '*/.copied' (glob)

COPY_ALWAYS skips identical copies and reports updates

  $ echo 'COPY_ALWAYS="copied"' > .rcrc
  $ rcup copied
  $ echo updated > .dotfiles/copied
  $ rcup -f copied
  '*/.dotfiles/copied' -> '*/.copied' (glob)
  $ cat .copied
  updated

COPY_ALWAYS replaces an identical symlink with a copy

  $ rm .rcrc
  $ echo always > .dotfiles/always
  $ rcup always
  '*/.dotfiles/always' -> '*/.always' (glob)
  $ assert_linked "$HOME/.always" "$HOME/.dotfiles/always"
  $ echo 'COPY_ALWAYS="always"' > .rcrc
  $ rcup always
  '*/.dotfiles/always' -> '*/.always' (glob)
  $ refute 'COPY_ALWAYS should replace symlink with copy' -h .always
  $ cat .always
  always

Report identical files that are replaced with symlinks

  $ cp .dotfiles/example .identical
  $ cp .dotfiles/example .dotfiles/identical
  $ rcup identical
  '*/.dotfiles/identical' -> '*/.identical' (glob)
  $ assert_linked "$HOME/.identical" "$HOME/.dotfiles/identical"

Do not report changes when an overwrite is declined

  $ echo original > .conflict
  $ echo replacement > .dotfiles/conflict
  $ output=$(printf 'n\n' | rcup conflict)
  $ printf '%s\n' "$output" | sed 's/ $//'
  overwrite */.conflict? [ynaq] (glob)
  $ cat .conflict
  original

Report confirmed overwrites

  $ printf 'y\n' | rcup conflict
  overwrite */.conflict? [ynaq] '*/.dotfiles/conflict' -> '*/.conflict' (glob)
  $ assert_linked "$HOME/.conflict" "$HOME/.dotfiles/conflict"

Quiet mode suppresses change messages without suppressing the change

  $ touch '.dotfiles/quiet file'
  $ rcup -q 'quiet file'
  $ assert_linked "$HOME/.quiet file" "$HOME/.dotfiles/quiet file"

Verbose mode prints each operation once

  $ touch .dotfiles/verbose
  $ rcup -v verbose
  '*/.dotfiles/verbose' -> '*/.verbose' (glob)
  $ rcup -v verbose
  identical */.verbose (glob)

Paths containing spaces are printed intact

  $ mkdir '.dotfiles/sub dir'
  $ touch '.dotfiles/sub dir/example'
  $ rcup 'sub dir/example'
  '*/.dotfiles/sub dir/example' -> '*/.sub dir/example' (glob)
  $ assert_linked "$HOME/.sub dir/example" "$HOME/.dotfiles/sub dir/example"

Failed operations do not produce change messages

  $ cat > .rcrc <<'EOF'
  > ln_v() { echo 'link failed' >&2; return 1; }
  > cp_v() { echo 'copy failed' >&2; return 1; }
  > EOF
  $ touch .dotfiles/failure
  $ rcup failure
  link failed
  [1]
  $ refute 'failed link should not exist' -e .failure
  $ rcup -C failure
  copy failed
  [1]
  $ refute 'failed copy should not exist' -e .failure

Installation failures return nonzero when a destination blocks a directory

  $ mkdir -p .dotfiles/blocked
  > touch .dotfiles/blocked/file
  $ echo destination > .blocked
  $ rcup blocked/file 2>/dev/null
  [1]
  $ cat .blocked
  destination

Replacement failures leave the existing link untouched

  $ cat > .rcrc <<'EOF'
  > rm_v() { echo "remove failed" >&2; return 9; }
  > EOF
  $ touch .dotfiles/old
  $ touch .dotfiles/remove-failure
  $ ln -s "$HOME/.dotfiles/old" .remove-failure
  $ rcup remove-failure
  remove failed
  [9]
  $ assert_linked "$HOME/.remove-failure" "$HOME/.dotfiles/old"

An existing directory conflicts with a regular file even when a child matches

  $ rm .rcrc
  $ mkdir .profile
  $ echo settings > .dotfiles/profile
  $ cp .dotfiles/profile .profile/profile
  $ echo private > .profile/local
  $ printf 'n\n' | rcup profile > prompt
  $ grep 'overwrite' prompt >/dev/null
  $ cat .profile/local
  private

A mapping that selects the source itself cannot replace or remove it

  $ echo settings > self
  $ rcup -K -d "$HOME" -U self self
  rcm: destination overlaps its source: */self (glob)
  [1]
  $ test ! -L self && cat self
  settings
  $ echo original > self-down
  $ COPY_ALWAYS=self-down rcdn -K -d "$HOME" -U self-down self-down
  rcm: destination overlaps its source: */self-down (glob)
  [1]
  $ test ! -L self-down && cat self-down
  original

Repeated installations of copied directories compare their full contents

  $ mkdir -p .dotfiles/editor/templates
  $ echo original > .dotfiles/editor/templates/main
  $ COPY_ALWAYS=editor rcup -qS editor editor
  $ test ! -L .editor && test -f .editor/templates/main
  $ ln .editor/templates/main policy-copy-witness
  $ COPY_ALWAYS=editor rcup -S editor editor </dev/null
  $ test .editor/templates/main -ef policy-copy-witness
  $ echo local > .editor/templates/main
  $ printf 'n\n' | COPY_ALWAYS=editor rcup -S editor editor > prompt
  $ grep overwrite prompt >/dev/null && cat .editor/templates/main
  local

Whole-directory copies preserve link targets and entry types, including hidden entries

  $ tree=.dotfiles/bundle
  $ mkdir -p "$tree/.parts"
  $ printf 'same bytes\n' > "$tree/.parts/first"
  $ cp "$tree/.parts/first" "$tree/.parts/second"
  $ ln -s first "$tree/.parts/current"
  $ copy_bundle() { COPY_ALWAYS=bundle rcup -KS bundle "$@" bundle; }
  $ copy_bundle -q

  $ rm "$tree/.parts/current" && ln -s second "$tree/.parts/current"
  $ copy_bundle -qf
  $ readlink .bundle/.parts/current
  second

  $ rm "$tree/.parts/current" && cp "$tree/.parts/second" "$tree/.parts/current"
  $ copy_bundle -qf
  $ test ! -L .bundle/.parts/current && cmp "$tree/.parts/current" .bundle/.parts/current

  $ rm "$tree/.parts/current" && ln -s first "$tree/.parts/current"
  $ copy_bundle -qf
  $ readlink .bundle/.parts/current
  first

  $ ln -s missing "$tree/.parts/dangling"
  $ copy_bundle -qf
  $ readlink .bundle/.parts/dangling
  missing
  $ copy_bundle </dev/null

  $ target=$(printf 'missing\nx')
  $ rm "$tree/.parts/dangling" && ln -s "${target%x}" "$tree/.parts/dangling"
  $ copy_bundle -qf
  $ readlink "$tree/.parts/dangling" > expected
  $ readlink .bundle/.parts/dangling > actual && cmp expected actual

  $ mkdir .bundle/..extra
  $ copy_bundle -qf
  $ test ! -e .bundle/..extra

-C uses the whole-directory copy policy for both comparison and replacement

  $ mkdir .dotfiles/cli-editor
  $ echo original > .dotfiles/cli-editor/settings
  $ cp .dotfiles/cli-editor/settings .dotfiles/cli-editor/other
  $ ln -s settings .dotfiles/cli-editor/current
  $ rcup -qKS cli-editor cli-editor
  $ test -L .cli-editor
  $ rcup -qKCS cli-editor cli-editor
  $ test -d .cli-editor && test ! -L .cli-editor
  $ ln .cli-editor/settings copy-witness
  $ chmod 0644 .cli-editor/settings && chmod 0600 .dotfiles/cli-editor/settings
  $ rcup -KCS cli-editor cli-editor </dev/null
  '*/.dotfiles/cli-editor' -> '*/.cli-editor' (glob)
  $ test ! .cli-editor/settings -ef copy-witness
  $ find .cli-editor/settings -perm 0600
  .cli-editor/settings
  $ rm .dotfiles/cli-editor/current && ln -s other .dotfiles/cli-editor/current
  $ rcup -qKfCS cli-editor cli-editor
  $ readlink .cli-editor/current
  other

Regular-only directory comparisons include binary contents and entry types

  $ mkdir -p .dotfiles/plain/subdir
  $ printf 'first\000second' > .dotfiles/plain/subdir/.config
  $ COPY_ALWAYS=plain rcup -qKS plain plain
  $ echo 'cmp() { touch "$HOME/per-file-cmp"; command cmp "$@"; }' > .rcrc
  $ COPY_ALWAYS=plain rcup -KS plain plain </dev/null
  $ if diff -qr .dotfiles/plain .plain >/dev/null 2>&1; then test ! -e per-file-cmp; fi
  $ printf 'first\000edited' > .plain/subdir/.config
  $ COPY_ALWAYS=plain rcup -qKfS plain plain
  $ if diff -qr .dotfiles/plain .plain >/dev/null 2>&1; then test ! -e per-file-cmp; fi
  $ cmp .dotfiles/plain/subdir/.config .plain/subdir/.config
  $ mv .plain/subdir/.config saved
  $ mkdir .plain/subdir/.config
  $ mv saved .plain/subdir/.config/.config
  $ COPY_ALWAYS=plain rcup -qKfS plain plain
  $ test -f .plain/subdir/.config && cmp .dotfiles/plain/subdir/.config .plain/subdir/.config

A comparison error retries the unchanged tree entry by entry

  $ rm -f per-file-cmp
  $ echo 'diff() { return 2; }' >> .rcrc
  $ COPY_ALWAYS=plain rcup -KS plain plain </dev/null
  $ test -e per-file-cmp
  $ rm .rcrc
