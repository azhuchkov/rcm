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
