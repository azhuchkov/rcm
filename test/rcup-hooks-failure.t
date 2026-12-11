  $ . "$TESTDIR/helper.sh"

Pre-up hooks failing should prevent rcup continuing

  $ mkdir -p .dotfiles/hooks/pre-up
  > printf "#!/bin/sh\necho '1'\nexit 7\n" > .dotfiles/hooks/pre-up/00-test.sh
  > printf "#!/bin/sh\necho '2'\n" > .dotfiles/hooks/pre-up/01-test.sh

  $ chmod +x .dotfiles/hooks/pre-up/00-test.sh
  > chmod +x .dotfiles/hooks/pre-up/01-test.sh

  $ rcup
  1
  pre-up hook */.dotfiles/hooks/pre-up/00-test.sh exited non-zero (7) (glob)
  [7]

A later dotfiles directory must not hide a failed hook

  $ mkdir -p .other-dotfiles/hooks
  $ echo 'echo unexpected-hook' > .other-dotfiles/hooks/pre-up
  $ chmod +x .other-dotfiles/hooks/pre-up
  $ touch .dotfiles/example
  $ env DOTFILES_DIRS=".dotfiles .other-dotfiles" rcup
  1
  pre-up hook .dotfiles/hooks/pre-up/00-test.sh exited non-zero (7)
  [7]
  $ refute 'pre-up failure should prevent installation' -L .example

Post-up failures also propagate across dotfiles directories

  $ mv .dotfiles/hooks/pre-up .dotfiles/hooks/post-up
  $ mv .other-dotfiles/hooks/pre-up .other-dotfiles/hooks/post-up
  $ env DOTFILES_DIRS=".dotfiles .other-dotfiles" rcup -q
  1
  post-up hook .dotfiles/hooks/post-up/00-test.sh exited non-zero (7)
  [7]
  $ assert_linked "$HOME/.example" "$HOME/.dotfiles/example"

Hook discovery rejects names that cannot be represented as records

  $ rm -rf .dotfiles/hooks
  > mkdir -p .dotfiles/hooks/pre-up
  > newline=$(printf '\nx')
  > newline=${newline%x}
  > hook_name=".dotfiles/hooks/pre-up/bad${newline}name"
  > printf '#!/bin/sh\necho unexpected\n' > "$hook_name"
  > chmod +x "$hook_name"
  $ rcup -q
  pre-up hook path contains a newline or cannot be enumerated: */.dotfiles/hooks/pre-up (glob)
  [1]
