  $ . "$TESTDIR/helper.sh"

Missing inputs are reported on stderr before moving any valid input

  $ echo valid > .valid
  $ mkrc -q .valid .missing 'missing file' > output
  mkrc: file not found: .missing
  mkrc: file not found: missing file
  [1]
  $ cat output
  $ cat .valid
  valid
  $ refute 'valid input should not be moved' -e .dotfiles/valid

A missing input must not install a pre-existing repository copy

  $ echo repository > .dotfiles/missing
  $ mkrc .missing
  mkrc: file not found: .missing
  [1]
  $ refute 'missing input should not be installed' -L .missing
  $ cat .dotfiles/missing
  repository

Failed moves stop before installation and before processing subsequent files

  $ echo 'mv_v() { echo "move failed" >&2; return 7; }' > .rcrc
  $ echo input > .missing
  $ mkrc .missing .valid
  move failed
  [7]
  $ refute 'failed move should not create a link' -L .missing
  $ cat .missing .dotfiles/missing .valid
  input
  repository
  valid

Failed directory creation stops before moving files

  $ echo 'mkdir() { echo "mkdir failed" >&2; return 6; }' > .rcrc
  $ mkrc .valid
  mkdir failed
  [6]
  $ cat .valid
  valid

Failed installation stops subsequent files and preserves the moved source

  $ cat > .rcrc <<'EOF'
  > INSTALL=fail_install
  > fail_install() { echo 'install failed' >&2; return 8; }
  > EOF
  $ echo first > .first
  $ mkrc .first .valid
  install failed
  [8]
  $ cat .dotfiles/first .valid
  first
  valid

Reject an existing repository directory before moving an imported directory

  $ mkdir .dotfiles/config
  > echo repository > .dotfiles/config/repository
  $ mkdir .config
  > echo imported > .config/imported
  $ echo valid > .valid
  $ mkrc .valid .config
  mkrc: destination is an existing directory: */.dotfiles/config (glob)
  [1]
  $ cat .dotfiles/config/repository
  repository
  $ cat .config/imported
  imported
  $ cat .valid
  valid
  $ refute 'valid input should not be moved' -e .dotfiles/valid
  $ refute 'should not nest the imported directory' -e .dotfiles/config/.config

Reject an existing repository directory symlink before moving an input

  $ mkdir .dotfiles/link-target
  $ ln -s link-target .dotfiles/link-config
  $ mkdir .link-config
  > echo linked > .link-config/file
  $ mkrc .link-config
  mkrc: destination is an existing directory: */.dotfiles/link-config (glob)
  [1]
  $ cat .link-config/file
  linked

Reject destination paths that traverse a repository symlink

  $ mkdir -p outside-target link-parent
  > echo linked > link-parent/file
  $ ln -s ../outside-target .dotfiles/link-parent
  $ mkrc link-parent/file
  mkrc: destination path contains a symlink: */.dotfiles/link-parent (glob)
  [1]
  $ test -f link-parent/file
  $ test ! -e outside-target/file

Failed rcup reinstall returns its failure status

  $ echo reinstall > .reinstall
  $ echo 'ln_v() { echo "link failed" >&2; return 7; }' > .rcrc
  $ mkrc .reinstall
  link failed
  [7]
  $ refute 'failed reinstall should leave a home link' -L .reinstall
  $ cat .dotfiles/reinstall
  reinstall

Reject source paths that would escape the managed dotfiles tree

  $ mkdir -p outside
  > echo outside > outside/file
  $ mkdir sub
  $ cd sub
  $ mkrc ../outside/file
  mkrc: file path escapes the dotfiles directory: */sub/../outside/file (glob)
  [1]
  $ cd ..
  $ cat outside/file
  outside
  $ test ! -e .dotfiles/outside/file

Reject absolute source paths outside HOME

  $ outside_home="$HOME/../mkrc-failures-outside"
  $ mkdir -p "$outside_home"
  $ echo outside > "$outside_home/file"
  $ mkrc "$outside_home/file"
  mkrc: file path escapes the dotfiles directory: */mkrc-failures-outside/file (glob)
  [1]
  $ cat "$outside_home/file"
  outside

Preflight rejects reserved paths, invalid selectors and colliding imports

  $ mkdir -p .hooks
  $ touch .hooks/note
  $ mkrc .valid .hooks/note
  mkrc: reserved repository path: hooks/note
  [1]
  $ mkrc -t work/other .valid
  rcm: expected a single path component
  [1]
  $ touch valid
  $ mkrc .valid valid
  mkrc: multiple inputs select */.dotfiles/valid (glob)
  [1]
  $ test -f .valid && test -f valid && test ! -e .dotfiles/valid

Equivalent component spellings are rejected before moving the first input

  $ rm .rcrc
  $ mkdir .cfg
  $ echo original > .cfg/item
  $ mkrc -qK .valid .cfg/item .cfg//./item
  mkrc: multiple inputs select */.dotfiles/cfg/item (glob)
  [1]
  $ test ! -L .valid && test ! -L .cfg/item && cat .valid .cfg/item
  valid
  original
  $ test ! -e .dotfiles/cfg && test ! -e .dotfiles/valid

The repository filesystem determines which destination names are aliases

  $ touch .dotfiles/case-probe
  $ echo first > .bar
  $ echo second > BAR
  $ mkdir -p .Hooks
  $ echo note > .Hooks/note
  $ (if test -e .dotfiles/CASE-PROBE; then
  >   mkrc -qK .bar BAR >output 2>&1 && exit 1
  >   test ! -e .dotfiles/bar && test ! -L .bar && test ! -L BAR &&
  >     test "$(cat .bar)" = first && test "$(cat BAR)" = second || exit 1
  >   mkrc -qK .valid .Hooks/note >output 2>&1 && exit 1
  >   test ! -L .valid && test "$(cat .valid)" = valid && test ! -e .dotfiles/hooks &&
  >     test ! -L .Hooks/note && test "$(cat .Hooks/note)" = note
  > else
  >   mkrc -qK .bar BAR .Hooks/note &&
  >     test "$(cat .dotfiles/bar)" = first && test "$(cat .dotfiles/BAR)" = second &&
  >     test "$(cat .dotfiles/Hooks/note)" = note
  > fi)

Preflight removes its temporary entries after success and failure

  $ test -z "$(find .dotfiles -name '.mkrc.*' -print)"
