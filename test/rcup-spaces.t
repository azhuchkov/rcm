  $ . "$TESTDIR/helper.sh"

Should create symlinks for files in directories with whitespace in their names

  $ mkdir .dotfiles/sub\ dir
  > touch .dotfiles/sub\ dir/example

  $ rcup >/dev/null

  $ assert_linked "$HOME/.sub dir/example" "$HOME/.dotfiles/sub dir/example"

Shell metacharacters in filenames are treated literally

  $ touch '.dotfiles/unsafe; touch pwned'
  $ rcup -q 'unsafe; touch pwned'
  $ refute 'rcup must not execute filename text' -e pwned
  $ assert_linked "$HOME/.unsafe; touch pwned" "$HOME/.dotfiles/unsafe; touch pwned"
  $ rcdn -q 'unsafe; touch pwned'
  $ refute 'rcdn must not execute filename text' -e pwned

Shell metacharacters cannot create files through operand evaluation

  $ touch '.dotfiles/unsafe;>pwned'
  $ rcup -q 'unsafe;>pwned'
  $ refute 'rcup must not evaluate redirections in filenames' -e pwned
  $ assert_linked "$HOME/.unsafe;>pwned" "$HOME/.dotfiles/unsafe;>pwned"
  $ rcdn -q 'unsafe;>pwned'
  $ refute 'rcdn must not evaluate redirections in filenames' -e pwned

Operands containing the forwarding delimiter are rejected

  $ echo settings > '.dotfiles/unsafe name'
  $ rcup -q "$(printf 'unsafe\007name')" >/dev/null 2>err || echo rejected
  rejected
  $ cat err
  rcm: unsupported delimiter in pathname
  $ test ! -e '.unsafe name' && test ! -L '.unsafe name'
  $ cat '.dotfiles/unsafe name'
  settings
