  $ . "$TESTDIR/helper.sh"

Passing a linked file is rejected.
We need a second path not under what will be $HOME

  $ EXTDIR="${CRAMTMP}2"
  > mkdir -p "$EXTDIR"
  > echo 'Content' > "$EXTDIR/example"
  > ln -s "$EXTDIR/example" "$HOME/.example"

  $ mkrc .example
  '.example' is a symlink. Cannot process file.
  [1]

  $ refute "is a symlink" -h $HOME/.dotfiles/.example

Passing a file in one linked dir is rejected

  $ mkdir "$HOME/.config"
  > ln -s "$EXTDIR/" "$HOME/.config/tmpdir"

  $ mkrc -v .config/tmpdir/example
  '.config/tmpdir/example' path contains a symlink (tmpdir). Cannot process file.
  [1]

  $ refute "is a symlink" -h "$HOME/.dotfiles/config/tmpdir/example"

Passing a file through a linked directory with spaces is rejected

  $ ln -s "$EXTDIR/" "$HOME/.linked dir"
  $ mkrc -v ".linked dir/example"
  '.linked dir/example' path contains a symlink (.linked dir). Cannot process file.
  [1]

  $ assert "external source remains" -e "$EXTDIR/example"
  $ refute "repository copy is absent" -e "$HOME/.dotfiles/linked dir/example"
  $ assert "external source is regular" -f "$EXTDIR/example"
  $ refute "external source is not a symlink" -L "$EXTDIR/example"
  $ test "$(cat "$EXTDIR/example")" = Content

Absolute paths through linked directories with spaces are rejected

  $ mkrc -v "$HOME/.linked dir/example"
  '*/.linked dir/example' path contains a symlink (.linked dir). Cannot process file. (glob)
  [1]
  $ assert "absolute external source remains" -f "$EXTDIR/example"
  $ refute "absolute external source is not a symlink" -L "$EXTDIR/example"
  $ test "$(cat "$EXTDIR/example")" = Content

Symlinked HOME ancestors remain allowed

  $ mkdir -p real-home/.dotfiles real-home/.config
  > echo content > real-home/.config/file
  $ ln -s real-home alias-home
  $ env HOME="$PWD/alias-home" RCRC="$PWD/alias-home/.rcrc" mkrc -q "$PWD/alias-home/.config/file"
  $ test -f real-home/.dotfiles/config/file
  $ test -L real-home/.config/file
