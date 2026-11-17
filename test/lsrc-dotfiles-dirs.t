  $ . "$TESTDIR/helper.sh"

Should include all the dotfiles

  $ touch .dotfiles/example
  > mkdir .second-dotfiles/
  > touch .second-dotfiles/s-example
  > mkdir .third-dotfiles/
  > touch .third-dotfiles/t-example

  $ lsrc -d .second-dotfiles -d .third-dotfiles
  /*/.s-example:/*/.second-dotfiles/s-example (glob)
  /*/.t-example:/*/.third-dotfiles/t-example (glob)

Destination matching is literal, including brackets, dots, and glob characters

  $ touch '.second-dotfiles/config[1]' '.second-dotfiles/config*' .second-dotfiles/configX
  $ touch '.third-dotfiles/config[1]' '.third-dotfiles/config*' .third-dotfiles/config.
  $ lsrc -d .second-dotfiles -d .third-dotfiles 'config[1]' 'config*' configX config.
  /*/.config[1]:/*/.second-dotfiles/config[1] (glob)
  /*/.config*:/*/.second-dotfiles/config* (glob)
  /*/.configX:/*/.second-dotfiles/configX (glob)
  /*/.config.:/*/.third-dotfiles/config. (glob)
