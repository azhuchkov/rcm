  $ . "$TESTDIR/helper.sh"

Pre-hooks can add matching repositories. Use the resulting literal roots for
file selection and post-hooks, with and without explicit operands.

  $ for direction in up down; do
  >   for selection in explicit all; do
  >     (
  >       mkdir "$direction-$selection" && cd "$direction-$selection" || exit 1
  >       export HOME="$PWD"
  >       mkdir -p repo-a/hooks repo-b pending/hooks
  >       echo selected > pending/item
  >       printf '%s\n' 'mv "$HOME/pending" "$HOME/repo-[b]"' > "repo-a/hooks/pre-$direction"
  >       printf '%s\n' 'echo post >> "$HOME/ran"' > "pending/hooks/post-$direction"
  >       chmod +x "repo-a/hooks/pre-$direction" "pending/hooks/post-$direction"
  >       set --
  >       if [ "$selection" = explicit ]; then set -- item; fi
  >       if [ "$direction" = up ]; then
  >         rcup -q -d 'repo-*' "$@" && test -L .item && test "$(cat .item)" = selected || exit 1
  >       else
  >         ln -s "$HOME/repo-[b]/item" .item
  >         rcdn -q -d 'repo-*' "$@" && test ! -L .item || exit 1
  >       fi
  >       test "$(cat ran)" = post
  >     ) || echo "$direction-$selection failed"
  >   done
  > done

Empty -d uses the same fallback repository for listing, hooks and file operations

  $ mkdir -p other/hooks .dotfiles/hooks
  $ echo default > .dotfiles/default && echo configured > other/configured
  $ for dir in .dotfiles other; do
  >   for hook in pre-up post-up pre-down post-down; do
  >     printf 'echo "%s %s" >> "$HOME/hooks-ran"\n' "$dir" "$hook" > "$dir/hooks/$hook"
  >     chmod +x "$dir/hooks/$hook"
  >   done
  > done
  $ lsrc -d '' default
  */.default:*/.dotfiles/default (glob)
  $ rcup -q -d '' && test -L .default
  $ rcdn -q -d '' default && test ! -L .default
  $ echo 'DOTFILES_DIRS=other' > .rcrc
  $ lsrc -d '' configured
  */.configured:*/other/configured (glob)
  $ rcup -q -d '' configured && test -L .configured
  $ rcdn -q -d '' && test ! -L .configured
  $ cat hooks-ran
  .dotfiles pre-up
  .dotfiles post-up
  .dotfiles pre-down
  .dotfiles post-down
  other pre-up
  other post-up
  other pre-down
  other post-down
  $ lsrc -d '' -d .dotfiles -d '' default
  */.default:*/.dotfiles/default (glob)

Hooks inherit CLI patterns when DOTFILES_DIRS is exported

  $ rm .rcrc
  $ mkdir -p 'space repo/hooks' choice-a
  $ touch choice-a/item
  $ for hook in pre-up post-up pre-down post-down; do
  >   printf '%s\n' 'printf "%s\n" "${DOTFILES_DIRS-unset}"' > "space repo/hooks/$hook"
  >   chmod +x "space repo/hooks/$hook"
  > done
  $ DOTFILES_DIRS=other rcup -q -d 'space repo' -d 'choice-*' item
  space repo choice-*
  space repo choice-*
  $ test -L .item
  $ DOTFILES_DIRS=other rcdn -q -d 'space repo' -d 'choice-*' item
  space repo choice-*
  space repo choice-*
  $ test ! -L .item
  $ (unset DOTFILES_DIRS; rcup -q -d 'space repo' -d 'choice-*' item)
  unset
  unset
