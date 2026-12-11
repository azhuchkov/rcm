  $ . "$TESTDIR/helper.sh"

Overrides SYMLINK_DIRS with -s

  $ mkdir -p .dotfiles/eggplant_firetruck/lampshade
  > touch .dotfiles/eggplant_firetruck/lampshade/bottle

  $ echo 'SYMLINK_DIRS="eggplant_firetruck"' > $HOME/.rcrc

  $ rcup -s eggplant_firetruck
  '*/.dotfiles/eggplant_firetruck/lampshade/bottle' -> '*/.eggplant_firetruck/lampshade/bottle' (glob)
  $ assert_linked "$HOME/.eggplant_firetruck/lampshade/bottle" "$HOME/.dotfiles/eggplant_firetruck/lampshade/bottle"

Installation checks the destination parents before creating directories or files

  $ mkdir -p .dotfiles/editor/conf target
  $ echo settings > .dotfiles/editor/conf/settings
  $ rcup -g editor > install
  $ ln -s target .editor
  $ rcup -f editor
  rcup: destination has a symlinked parent: */.editor (glob)
  [1]
  $ test ! -e target/conf
  $ rcup -g editor > unsafe
  rcup: destination has a symlinked parent: */.editor (glob)
  [1]
  $ test ! -s unsafe
  $ sh install
  rcup: destination has a symlinked parent: */.editor (glob)
  [1]
  $ test ! -e target/conf
