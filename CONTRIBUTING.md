# Contributing to Playport

## Branches

| Branch | Starts from | Integrates into |
| --- | --- | --- |
| `main` | Production history | Sync production changes back to `develop` |
| `develop` | Shared integration history | Cut a release branch for production |
| `feature/<task>` | Current `develop` | `develop` through review |
| `release/<version>` | `develop` | `main` through review, then sync `main` into `develop` |
| `hotfix/<version>` | `main` | `main` through review, then sync `main` into `develop` and any open release branch that needs the fix |

Tag the reviewed production merge on `main` as `vMAJOR.MINOR.PATCH`. Preserve merge ancestry when integrating release branches or syncing long-lived branches. Use GitHub pull requests for shared integration and use plain Git commands for worktree management.

## Agent worktrees

On a new Mac checkout with Git Flow installed, fetch the existing branches and run `git flow init`. Choose `main`, `develop`, standard branch prefixes, and `v` as the tag prefix. If the clone only has a local `main` branch, create the integration branch first with `git branch --track develop origin/develop`.

Create a directory on your work drive and set its absolute path in local Git config.

```sh
mkdir -p "$WORKTREE_ROOT"
git config --local playport.worktreeRoot "$WORKTREE_ROOT"
```

From a clean `develop` checkout, integrate any upstream changes before starting new tasks.

```sh
git fetch origin
git merge --ff-only origin/develop
./scripts/new-agent-worktree.sh pp-01-device-probe
```

The script prints the new worktree path and creates `feature/pp-01-device-probe` from local `develop`. Open that path as the agent's workspace. If local and remote `develop` have diverged, resolve the divergence on the integration checkout before assigning more tasks. For related tasks agree on the starting commit at handoff.

Give each agent the task and requirement IDs, acceptance checks, worktree path, and any dependency on another task. Use the pull request template for the handoff. Keep local build output and diagnostic files on the work drive and remove a clean worktree with `git worktree remove <path>` after integration.

## Validation

The repository starts with requirements and tooling. For documentation changes, check links, requirement references, and `git diff --check`. For shell changes, run `sh -n` and exercise worktree creation in a temporary repository. The first iOS milestone adds reproducible device and simulator build commands.
