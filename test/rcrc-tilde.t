  $ . "$TESTDIR/helper.sh"

rcrc should accept a DOTFILES_DIR with a ~ instead of $HOME

  $ mkdir ~/.other-dotfiles
  > touch ~/.other-dotfiles/o-example

  $ echo 'DOTFILES_DIRS="~/.other-dotfiles"' > alt-rcrc
  $ RCRC=./alt-rcrc lsrc
  /*/.o-example:/*/.other-dotfiles/o-example (glob)

rcrc should run hooks with ~ instead of $HOME

  $ mkdir ~/.other-dotfiles/hooks -p
  > printf "#!/bin/sh\necho 'ran'\n" > ~/.other-dotfiles/hooks/post-up
  > chmod +x ~/.other-dotfiles/hooks/post-up
  > RCRC=./alt-rcrc rcup
  '*/.other-dotfiles/o-example' -> '*/.o-example' (glob)
  ran

DOTFILES_DIRS values are treated as path data

  $ mkdir '$HOME'
  $ touch '$HOME/literal'
  $ env DOTFILES_DIRS='$HOME' lsrc literal | sed "s|$HOME|HOME|g"
  HOME/.literal:HOME/$HOME/literal (glob)

Home paths with spaces and quotes select the same repository for hooks and files

  $ alternate="$PWD/user's home"
  $ mkdir -p "$alternate/.dotfiles/hooks"
  $ touch "$alternate/.dotfiles/selected"
  $ printf '#!/bin/sh\necho selected-hook\n' > "$alternate/.dotfiles/hooks/pre-up"
  $ chmod +x "$alternate/.dotfiles/hooks/pre-up"
  $ HOME="$alternate" rcup -q selected
  selected-hook
  $ test -L "$alternate/.selected"
  $ HOME="$alternate" rcup -g selected > generated
  $ rm "$alternate/.selected"
  $ sh generated
  $ test -L "$alternate/.selected"

Directory globs expand once after tilde expansion and keep spaces in matches

  $ mkdir -p 'group dots/a' 'group dots/b'
  $ touch 'group dots/a/first' 'group dots/b/second'
  $ rcup -qK -d '~/group dots/*' first second
  $ test -L .first && test -L .second
