# Security model for rcm

rcm runs with the invoking user's filesystem permissions. Its assets are
the selected dotfiles repositories, configuration and credentials in the
destination home, other files reachable by that user, and the integrity of
any standalone installer emitted by `rcup -g`.

The cases considered here include unexpected names from a checkout, stale
links in an existing home, collisions with unmanaged files, and mistakes in
file selection. An attacker who already controls rcrc or an executable hook
can run arbitrary commands with the operator's permissions.

## Inputs and authority

- The user selects source directories, tags, host, file patterns and install
  policy. An explicit file operand selects entries within a source directory.
  Shell glob matching is part of selection. Names discovered by that matching
  remain data when rcm lists, installs, copies, or removes the entries.
- The shell, executable search path, rcm installation, process environment
  and rcrc file are trusted. rcrc is sourced shell code. The operator controls
  the destination root and the parents of the selected roots.
- A dotfiles repository is trusted for content and for any links it contains.
  Installed shell startup files can execute later. Executable hooks can run
  before and after an operation as the invoking user. Review a repository
  before use. `-K` skips hooks for that invocation.
- A generated installer has the same authority as any shell script its
  recipient runs. The generator must treat pathnames as literal arguments.
  Review the selected paths and trust the source tree on the machine where
  the script will run.

## Filesystem and command boundaries

- Keep file operations within their selected roots. An installation may
  replace a conflicting destination under the documented overwrite policy.
  Removal handles linked ancestor directories and paths selected by
  `COPY_ALWAYS`. It must preserve the destination root and avoid modifying
  children through a destination symlink.
- The listing protocol consists of one record per line with colon-separated
  fields. Reject names that cannot be represented unambiguously before using
  the listing for writes. Keep shell operators, quotes and glob characters
  in selected names literal when forwarding individual paths to utilities.
- Validate requested sources before acting on a listing. Report enumeration
  and file operation failures. Changes across multiple files and effects of
  hooks are not transactional. A failed operation can leave earlier changes
  in place.
- Run filesystem tests in a disposable home. Regressions cover both the
  selected files and the neighboring data that must survive an operation.

## Assumptions and limits

The shell implementation checks paths and subsequently invokes filesystem
utilities by name. It assumes that no other process replaces directory
components between those steps. Use private, stable roots and run as the
intended user. Running rcm with elevated privileges, processing hostile
repositories in isolation, and defending against concurrent writers require
controls outside rcm.

Each command-line source-directory argument is a separate pattern. Configured
source directories and file patterns retain their historical word-list syntax.
The listing format reserves colon and newline. The operand transport also
reserves tab and BEL. There is no installed-file ownership
database. A later removal uses the current sources and configuration, so
changes to either may change the set of destinations selected for removal.
If the current source is a whole-directory copy under `COPY_ALWAYS`, removal
also deletes any replacement directory and its contents at that destination.

The checks are per operation and per source/destination pair. Keep managed
destinations separate from repositories and their aliases. rcm does not build
a global conflict graph across repositories. Directory contents, hook lists
and generated plans are expected to fit in memory. Distribution builds,
release credentials, and the remote hosting environment have separate trust
boundaries from these local commands.
