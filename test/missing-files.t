  $ . "$TESTDIR/helper.sh"

All source commands report every missing source on stderr, even in quiet mode

  $ for command in rcup rcdn lsrc; do
  >   "$command" -q missing 'missing file' > output
  >   echo "status: $?"
  >   cat output
  > done
  rcup: file not found in dotfiles directories: missing
  rcup: file not found in dotfiles directories: missing file
  status: 1
  rcdn: file not found in dotfiles directories: missing
  rcdn: file not found in dotfiles directories: missing file
  status: 1
  lsrc: file not found in dotfiles directories: missing
  lsrc: file not found in dotfiles directories: missing file
  status: 1

Do not install or remove valid files when another requested source is missing

  $ touch .dotfiles/example
  $ rcup example missing
  rcup: file not found in dotfiles directories: missing
  [1]
  $ refute 'should not install on validation failure' -L .example
  $ rcup -q example
  $ rcdn example missing
  rcdn: file not found in dotfiles directories: missing
  [1]
  $ assert_linked "$HOME/.example" "$HOME/.dotfiles/example"

Accept sources in any selected directory, host, or tag

  $ mkdir -p .other-dotfiles/host-test .other-dotfiles/tag-work
  $ touch .other-dotfiles/host-test/hosted .other-dotfiles/tag-work/tagged
  $ for command in rcup rcdn lsrc; do
  >   "$command" -q -d .dotfiles -d .other-dotfiles -B test -t work ./hosted ././tagged
  >   echo "status: $?"
  > done
  status: 0
  status: 0
  status: 0

Only selected directories and tags count

  $ rcup -d .dotfiles hosted
  rcup: file not found in dotfiles directories: hosted
  [1]
  $ rcdn -d .other-dotfiles tagged
  rcdn: file not found in dotfiles directories: tagged
  [1]

Existing empty directories and excluded files are valid sources

  $ mkdir .dotfiles/empty
  $ for command in rcup rcdn lsrc; do
  >   "$command" -x example example empty
  >   echo "status: $?"
  > done
  status: 0
  status: 0
  status: 0

Missing installed destinations remain silent when their source exists

  $ rcdn -q example
  $ rcdn example

Paths with spaces and brackets retain their meaning

  $ mkdir -p '.dotfiles/sub dir[1]'
  $ touch '.dotfiles/sub dir[1]/example'
  $ rcup -q 'sub dir[1]/example'
  $ assert_linked "$HOME/.sub dir[1]/example" "$HOME/.dotfiles/sub dir[1]/example"
  $ rcdn 'sub dir[1]/example'
  removed '*/.sub dir[1]/example' (glob)

Empty source directories are still a valid no-op without explicit operands

  $ mkdir .empty-dotfiles
  $ rcup -d .empty-dotfiles
  $ rcdn -d .empty-dotfiles

Glob operands expand in plain, selected host, and selected tag sources

  $ touch .other-dotfiles/vimrc .other-dotfiles/viminfo
  $ touch .other-dotfiles/host-test/host-glob .other-dotfiles/tag-work/tag-glob
  $ rcup -q -d .dotfiles -d .other-dotfiles -B test -t work 'vim*' 'host-?lob' 'tag-[g]lob'
  $ assert_linked "$HOME/.vimrc" "$HOME/.other-dotfiles/vimrc"
  $ assert_linked "$HOME/.viminfo" "$HOME/.other-dotfiles/viminfo"
  $ assert_linked "$HOME/.host-glob" "$HOME/.other-dotfiles/host-test/host-glob"
  $ assert_linked "$HOME/.tag-glob" "$HOME/.other-dotfiles/tag-work/tag-glob"
  $ rcdn -q -d .dotfiles -d .other-dotfiles -B test -t work 'vim*' 'host-?lob' 'tag-[g]lob'
  $ refute 'vimrc should be removed' -L .vimrc
  $ refute 'viminfo should be removed' -L .viminfo
  $ refute 'host file should be removed' -L .host-glob
  $ refute 'tag file should be removed' -L .tag-glob

Unmatched globs still fail without changing matched files

  $ rcup -q -d .other-dotfiles 'vim*' 'missing*'
  rcup: file not found in dotfiles directories: missing*
  [1]
  $ refute 'matched file should not be installed on failure' -L .vimrc
  $ rcup -q -d .other-dotfiles 'vim*'
  $ rcdn -q -d .other-dotfiles 'vim*' 'missing*'
  rcdn: file not found in dotfiles directories: missing*
  [1]
  $ assert_linked "$HOME/.vimrc" "$HOME/.other-dotfiles/vimrc"

Source-directory globs expand across multiple directories for both commands

  $ mkdir -p dots-one dots-two/host-test dots-two/tag-work
  $ touch dots-two/example dots-two/host-test/hosted dots-two/tag-work/tagged
  $ rcup -q -d 'dots-*' -B test -t work example 'host*' 'tag*'
  $ assert_linked "$HOME/.example" "$HOME/dots-two/example"
  $ assert_linked "$HOME/.hosted" "$HOME/dots-two/host-test/hosted"
  $ assert_linked "$HOME/.tagged" "$HOME/dots-two/tag-work/tagged"
  $ rcdn -q -d 'dots-*' -B test -t work example 'host*' 'tag*'
  $ refute 'plain file should be removed' -L .example
  $ refute 'host file should be removed' -L .hosted
  $ refute 'tag file should be removed' -L .tagged

Configured source-directory globs work too

  $ echo 'DOTFILES_DIRS="dots-*"' > .rcrc
  $ rcup -q example
  $ assert_linked "$HOME/.example" "$HOME/dots-two/example"
  $ rcdn -q example
  $ refute 'configured source file should be removed' -L .example
  $ rm .rcrc

An unmatched source-directory glob still reports missing operands

  $ for command in rcup rcdn lsrc; do
  >   "$command" -q -d 'absent-dots-*' example
  >   echo "status: $?"
  > done
  rcup: file not found in dotfiles directories: example
  status: 1
  rcdn: file not found in dotfiles directories: example
  status: 1
  lsrc: file not found in dotfiles directories: example
  status: 1

lsrc accepts operand and directory globs without losing spaces in explicit names

  $ lsrc -d 'dots-*' -B test -t work 'exam*' 'host*' 'tag*'
  */.hosted:*/dots-two/host-test/hosted (glob)
  */.tagged:*/dots-two/tag-work/tagged (glob)
  */.example:*/dots-two/example (glob)
  $ lsrc 'sub dir[1]/example'
  */.sub dir[1]/example:*/.dotfiles/sub dir[1]/example (glob)
  $ lsrc example 'no-match*'
  lsrc: file not found in dotfiles directories: no-match*
  [1]
  $ lsrc -d .empty-dotfiles
