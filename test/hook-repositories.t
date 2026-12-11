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
