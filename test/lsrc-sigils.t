  $ . "$TESTDIR/helper.sh"

Should print @ for links

  $ touch .dotfiles/example

  $ lsrc -F
  /*/.example:/*/.dotfiles/example:@ (glob)

Should print X for files in COPY_ALWAYS

  $ touch .dotfiles/copy

  $ COPY_ALWAYS=copy lsrc -F
  /*/.copy:/*/.dotfiles/copy:X (glob)
  /*/.example:/*/.dotfiles/example:@ (glob)

Should print $ for directory links

  $ mkdir .dotfiles/folder

  $ SYMLINK_DIRS=folder COPY_ALWAYS=copy lsrc -F
  /*/.copy:/*/.dotfiles/copy:X (glob)
  /*/.example:/*/.dotfiles/example:@ (glob)
  /*/.folder:/*/.dotfiles/folder:$ (glob)

COPY_ALWAYS patterns match nested paths consistently from a source subdirectory

  $ mkdir -p .dotfiles/nested
  $ touch .dotfiles/nested/settings.conf
  $ COPY_ALWAYS='*.conf' lsrc -F nested
  /*/.nested/settings.conf:/*/.dotfiles/nested/settings.conf:X (glob)
