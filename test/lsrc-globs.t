  $ . "$TESTDIR/helper.sh"

Keeps globs as globs

  $ mkdir vimulator
  > lsrc -vvv -x '*vim*' 2>&1 | grep exclude_file_globs
  exclude_file_globs: *vim*

Match patterns without reinterpreting metacharacters in matching filenames

  $ mkdir -p '.dotfiles/folder[1]/subfolder'
  $ touch '.dotfiles/folder[1]/subfolder/file'
  $ lsrc -U 'unused folder*' 'folder[1]/subfolder/file' | sed "s|$HOME|HOME|g"
  HOME/folder[1]/subfolder/file:HOME/.dotfiles/folder[1]/subfolder/file

Dotting exceptions also retain their patterns

  $ lsrc -U '*' -u 'unused folder*' 'folder[1]/subfolder/file' | sed "s|$HOME|HOME|g"
  HOME/.folder[1]/subfolder/file:HOME/.dotfiles/folder[1]/subfolder/file

Pattern matching leaves directory traversal globbing enabled

  $ lsrc -U 'folder*' | sed "s|$HOME|HOME|g"
  HOME/folder[1]/subfolder/file:HOME/.dotfiles/folder[1]/subfolder/file

An unrepresentable source name fails the whole installation plan

  $ touch .dotfiles/valid '.dotfiles/with:colon'
  $ rcup -Kq
  rcm: unsupported delimiter in pathname
  [1]
  $ test ! -e .valid

Directory cycles stop enumeration

  $ mkdir -p .other/tree
  $ ln -s . .other/tree/loop
  $ lsrc -d .other
  lsrc: directory cycle at */tree/loop (glob)
  [1]

Explicit operands stay relative to the selected source

  $ lsrc ../outside
  rcm: expected a relative file within the selected directory
  [1]
