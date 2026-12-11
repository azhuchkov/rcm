  $ . "$TESTDIR/helper.sh"

Should handle dotfiles with spaces

  $ touch  ".sublime text 3.config" .example 
  $ touch .some\ other.config

  $ mkrc ".sublime text 3.config" .example .some\ other.config
  '*/.dotfiles/sublime text 3.config' -> '*/.sublime text 3.config' (glob)
  '*/.dotfiles/example' -> '*/.example' (glob)
  '*/.dotfiles/some other.config' -> '*/.some other.config' (glob)

  $ assert_linked "$HOME/.sublime text 3.config" "$HOME/.dotfiles/sublime text 3.config"
  > assert_linked "$HOME/.example" "$HOME/.dotfiles/example"
  > assert_linked "$HOME/.some other.config" "$HOME/.dotfiles/some other.config"

Should handle hostnamed dotfiles with spaces

  $ touch  ".sublime text 4.config" .example2

  $ mkrc -o ".sublime text 4.config" .example2
  '*/.dotfiles/host-*/sublime text 4.config' -> '*/.sublime text 4.config' (glob)
  '*/.dotfiles/host-*/example2' -> '*/.example2' (glob)

  $ assert_linked "$HOME/.sublime text 4.config" "$HOME/.dotfiles/host-$(hostname)/sublime text 4.config"
  > assert_linked "$HOME/.example2" "$HOME/.dotfiles/host-$(hostname)/example2"

Should handle tagged dotfiles with spaces

  $ touch  ".sublime text 5.config" .example3

  $ mkrc -t whatever ".sublime text 5.config" .example3
  '*/.dotfiles/tag-whatever/sublime text 5.config' -> '*/.sublime text 5.config' (glob)
  '*/.dotfiles/tag-whatever/example3' -> '*/.example3' (glob)

  $ assert_linked "$HOME/.sublime text 5.config" "$HOME/.dotfiles/tag-whatever/sublime text 5.config"
  > assert_linked "$HOME/.example3" "$HOME/.dotfiles/tag-whatever/example3"

Force-symlink handles filenames with spaces without splitting the option value

  $ touch ".force symlink"
  $ mkrc -S ".force symlink"
  '*/.dotfiles/force symlink' -> '*/.force symlink' (glob)
  $ assert_linked "$HOME/.force symlink" "$HOME/.dotfiles/force symlink"

Reinstall paths with glob characters stay literal

  $ literal='literal[1]*'
  $ touch "$literal" literal1x
  $ mkrc -S "$literal"
  '*/.dotfiles/literal[1]*' -> '*/.literal[1]*' (glob)
  $ assert_linked "$HOME/.$literal" "$HOME/.dotfiles/$literal"
  $ test -f literal1x
  $ refute 'an unselected glob match should remain untouched' -e .literal1x

Parent directories containing printf sequences are treated as filename data

  $ mkdir -p 'pct%shome/.dotfiles'
  $ touch 'pct%shome/.example'
  $ (cd 'pct%shome' && env HOME="$PWD" RCRC="$PWD/.rcrc" mkrc .example)
  '*/pct%shome/.dotfiles/example' -> '*/pct%shome/.example' (glob)
  $ assert_linked "$HOME/pct%shome/.example" "$HOME/pct%shome/.dotfiles/example"

Per-import directory policy applies to the literal directory name

  $ mkdir '.my [editor]'
  $ touch '.my [editor]/settings'
  $ mkrc -qS '.my [editor]'
  $ test -L '.my [editor]' && test -f '.my [editor]/settings'
