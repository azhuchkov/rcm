  $ . "$TESTDIR/helper.sh"

Pre-down hooks failing should prevent rcdn continuing

  $ mkdir -p .dotfiles/hooks/pre-down
  > printf "#!/bin/sh\necho '1'\nexit 7\n" > .dotfiles/hooks/pre-down/00-test.sh
  > printf "#!/bin/sh\necho '2'\n" > .dotfiles/hooks/pre-down/01-test.sh

  $ chmod +x .dotfiles/hooks/pre-down/00-test.sh
  > chmod +x .dotfiles/hooks/pre-down/01-test.sh

  $ rcdn
  1
  pre-down hook */.dotfiles/hooks/pre-down/00-test.sh exited non-zero (7) (glob)
  [7]

A later dotfiles directory must not hide a failed hook

  $ mkdir -p .other-dotfiles/hooks
  $ echo 'echo unexpected-hook' > .other-dotfiles/hooks/pre-down
  $ chmod +x .other-dotfiles/hooks/pre-down
  $ touch .dotfiles/example
  $ rcup -q
  $ env DOTFILES_DIRS=".dotfiles .other-dotfiles" rcdn
  1
  pre-down hook .dotfiles/hooks/pre-down/00-test.sh exited non-zero (7)
  [7]
  $ assert_linked "$HOME/.example" "$HOME/.dotfiles/example"

Post-down failures also propagate across dotfiles directories

  $ mv .dotfiles/hooks/pre-down .dotfiles/hooks/post-down
  $ mv .other-dotfiles/hooks/pre-down .other-dotfiles/hooks/post-down
  $ env DOTFILES_DIRS=".dotfiles .other-dotfiles" rcdn -q
  1
  post-down hook .dotfiles/hooks/post-down/00-test.sh exited non-zero (7)
  [7]
  $ refute 'file should be removed before post-down failure' -L .example

