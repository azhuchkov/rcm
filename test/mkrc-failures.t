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

Failed rcup reinstall returns its failure status

  $ echo reinstall > .reinstall
  $ echo 'ln_v() { echo "link failed" >&2; return 7; }' > .rcrc
  $ mkrc .reinstall
  link failed
  [7]
  $ refute 'failed reinstall should leave a home link' -L .reinstall
  $ cat .dotfiles/reinstall
  reinstall
