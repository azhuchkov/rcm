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

  $ echo private > outside
  $ lsrc ../outside > listing
  rcm: expected a relative file within the selected directory
  [1]
  $ test ! -s listing && cat outside
  private

Hidden-file patterns select real entries and ignore directory navigation entries

  $ mkdir -p plain/nested
  $ touch plain/.one plain/nested/.two
  $ lsrc -d plain '.*' 'nested/.*' | sed "s|$HOME|HOME|g"
  HOME/..one:HOME/plain/.one
  HOME/.nested/.two:HOME/plain/nested/.two
  $ lsrc -d plain .
  rcm: expected a relative file within the selected directory
  [1]

A match reachable only through a navigation entry is still missing

  $ touch parent-only
  $ lsrc -d plain '.*/parent-only'
  lsrc: file not found in dotfiles directories: .*/parent-only
  [1]
