# Playport agent instructions

Follow [the Git Flow workflow](CONTRIBUTING.md) for branch creation and integration. Read the [product requirements](docs/requirements.md) and [development plan](docs/development-plan.md) when the task changes product behavior.

## Working on a task

- Use one feature branch and one worktree per task. Use a task ID in the branch name when one exists. Check the branch, starting commit, and status before editing.
- State the requirement IDs, acceptance criteria, and files you expect to touch. Coordinate shared interfaces and schema changes with the person integrating the work. Keep edits within the task and preserve work by other contributors.
- Keep game fixtures original, synthetic, or explicitly redistributable. Store real game files, build output, and device logs outside the repository. Record fixture provenance and use redacted output when sharing evidence. Keep credentials and signing material in the platform credential store.
- Run the checks required by the task. Report the commands and outcomes, the device and OS where relevant, and what remains unverified. A simulator check and a physical-device check count as different evidence.
- Handoff with the branch, commit, worktree path, requirement IDs, and any follow-up. Leave the worktree available until handoff is complete.
