  $ . "$TESTDIR/helper.sh"

Include patterns override exclusions and preserve the following operands

  $ touch .dotfiles/keep .dotfiles/remove
  $ rcup -q
  $ rcdn -x remove -I remove remove
  removed '*/.remove' (glob)
  $ assert_linked "$HOME/.keep" "$HOME/.dotfiles/keep"
  $ refute 'included file should be removed' -L .remove

The hook flag takes no argument and preserves the following operand

  $ touch .dotfiles/other
  $ rcup -q
  $ mkdir -p .dotfiles/hooks
  $ echo 'echo pre-down' > .dotfiles/hooks/pre-down
  $ chmod +x .dotfiles/hooks/pre-down
  $ rcdn -k remove
  pre-down
  removed '*/.remove' (glob)
  $ assert_linked "$HOME/.other" "$HOME/.dotfiles/other"
  $ rcdn -K other
  removed '*/.other' (glob)
  $ rm .dotfiles/hooks/pre-down

Directory recursion overrides configured symlink patterns

  $ mkdir -p .dotfiles/nested
  $ touch .dotfiles/nested/remove
  $ echo 'SYMLINK_DIRS="nested"' > .rcrc
  $ rcup -q -s nested nested
  $ touch .nested/unmanaged
  $ rcdn -s nested nested
  removed '*/.nested/remove' (glob)
  $ assert 'unmanaged file should remain' -f .nested/unmanaged
  $ refute 'nested link should be removed' -L .nested/remove
