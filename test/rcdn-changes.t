  $ . "$TESTDIR/helper.sh"

Report removed symlinks, but stay silent on subsequent runs

  $ touch .dotfiles/example
  $ rcup -q example
  $ rcdn example
  removed '*/.example' (glob)
  $ refute 'link should be removed' -L .example
  $ rcdn example

Report removed copies, but not missing copies

  $ echo 'COPY_ALWAYS="copied"' > .rcrc
  $ echo copied > .dotfiles/copied
  $ rcup -q copied
  $ rcdn copied
  removed '*/.copied' (glob)
  $ refute 'copy should be removed' -e .copied
  $ rcdn copied

Skip regular files that are not configured as copies

  $ echo original > .example
  $ rcdn example
  $ cat .example
  original

Report dangling symlinks

  $ touch .dotfiles/dangling
  $ ln -s "$HOME/missing" .dangling
  $ rcdn dangling
  removed '*/.dangling' (glob)
  $ refute 'dangling link should be removed' -L .dangling

Quiet mode suppresses change messages

  $ touch .dotfiles/quiet
  $ rcup -q quiet
  $ rcdn -q quiet
  $ refute 'quiet link should be removed' -L .quiet

Verbose mode reports a removal once

  $ touch .dotfiles/verbose
  $ rcup -q verbose
  $ rcdn -v verbose
  removed '*/.verbose' (glob)
  $ refute 'verbose link should be removed' -L .verbose

Paths containing spaces are printed intact

  $ mkdir '.dotfiles/sub dir'
  $ touch '.dotfiles/sub dir/example'
  $ rcup -q 'sub dir/example'
  $ rcdn
  removed '*/.sub dir/example' (glob)
  $ refute 'nested link should be removed' -L '.sub dir/example'

Report removed directory symlinks

  $ mkdir .dotfiles/linked-dir
  $ touch .dotfiles/linked-dir/example
  $ rcup -q -S linked-dir linked-dir
  $ rcdn -S linked-dir linked-dir
  removed '*/.linked-dir' (glob)
  $ refute 'directory symlink should be removed' -L .linked-dir

Failed removals do not produce change messages or remove parent directories

  $ mkdir -p .dotfiles/nested
  $ touch .dotfiles/nested/failure
  $ rcup -q nested/failure
  $ echo 'rm_v() { echo "remove failed" >&2; return 1; }' >> .rcrc
  $ rcdn nested/failure
  remove failed
  [1]
  $ assert_linked "$HOME/.nested/failure" "$HOME/.dotfiles/nested/failure"

Selecting a descendant preserves an unmanaged parent link and its contents

  $ rm .rcrc
  $ mkdir -p .dotfiles/editor real
  $ touch .dotfiles/editor/settings real/settings
  $ ln -s real .editor
  $ COPY_ALWAYS='editor/settings' rcdn -K editor/settings
  rcdn: destination has a symlinked parent: */.editor (glob)
  [1]
  $ test -L .editor && test -f real/settings
  $ ln -s settings real/alias && touch .dotfiles/editor/alias
  $ rcdn -K editor/alias
  rcdn: destination has a symlinked parent: */.editor (glob)
  [1]
  $ test -L .editor && test -L real/alias

A copied regular file that became a directory requires manual resolution

  $ mkdir .copied
  $ touch .copied/notes
  $ COPY_ALWAYS=copied rcdn -K copied
  rcdn: expected a copied file, found a directory: */.copied (glob)
  [1]
  $ test -f .copied/notes

Cleanup stops at an empty destination root

  $ mkdir -p isolated .dotfiles/subdir
  $ touch .dotfiles/subdir/item
  $ HOME="$PWD/isolated" rcup -qK -d "$PWD/.dotfiles" subdir/item
  $ HOME="$PWD/isolated" rcdn -qK -d "$PWD/.dotfiles" subdir/item
  $ test -d isolated && test ! -e isolated/.subdir

A replacement directory is removed when its source is selected as a whole copy

  $ mkdir -p .dotfiles/package .package/local
  $ touch .package/local/notes
  $ COPY_ALWAYS=package rcdn -S package package
  removed '*/.package' (glob)
  $ test ! -e .package && test -d .dotfiles/package
