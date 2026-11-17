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

Selected dotfiles directories supply their own hooks

  $ mkdir -p .selected-dotfiles/hooks
  $ touch .selected-dotfiles/file
  $ printf '#!/bin/sh\nexit 7\n' > .selected-dotfiles/hooks/pre-down
  $ chmod +x .selected-dotfiles/hooks/pre-down
  $ rcup -q -d .selected-dotfiles file
  $ rcdn -d .selected-dotfiles file
  pre-down hook .selected-dotfiles/hooks/pre-down exited non-zero (7)
  [7]
  $ assert_linked "$HOME/.file" "$HOME/.selected-dotfiles/file"

Default hooks are ignored when a directory is selected explicitly

  $ rm .selected-dotfiles/hooks/pre-down
  $ mkdir -p .dotfiles/hooks
  $ printf '#!/bin/sh\nexit 9\n' > .dotfiles/hooks/pre-down
  $ printf '#!/bin/sh\nexit 9\n' > .dotfiles/hooks/post-down
  $ printf '#!/bin/sh\necho selected > "$HOME/selected-post-ran"\n' > .selected-dotfiles/hooks/post-down
  $ chmod +x .dotfiles/hooks/pre-down .dotfiles/hooks/post-down .selected-dotfiles/hooks/post-down
  $ rcdn -d .selected-dotfiles file
  removed '*/.file' (glob)
  $ cat "$HOME/selected-post-ran"
  selected
  $ refute 'selected file should be removed' -L .file
