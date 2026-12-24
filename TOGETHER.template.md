# Two Claudes work on this project

- **Claude 1**: first window, folder `<PROJECT>`, branch `<MAIN BRANCH>`
- **Claude 2**: second window, folder `<WORKTREE>`, branch `claude-2`

## Who writes what
Nobody changes a file of the other one. Reading is always fine. If you need a change there, send a message.

| Claude 1 | Claude 2 |
|---|---|
| | |

Shared files (lock files, version, changelog): only Claude 1.

## Jobs
**Claude 1:**
1.

**Claude 2:**
1.

## Rules
- Commit small and often, each on its own branch. Claude 2 never merges, pushes or changes `<MAIN BRANCH>`.
- When a piece is finished and tested, Claude 2 sends a message: commit, what changed, how it was tested. Claude 1 reviews it, merges it and runs the tests again.
- After a merge Claude 1 says so, and Claude 2 runs `git merge <MAIN BRANCH>` in its own folder.
- One heavy test at a time on this PC. Write it under "Test running" first and take it out afterwards.
- Never stop programs of the other window.

## Messages
- `mail.ps1 send <1|2> <file>` and `mail.ps1 wait <1|2>`, see the top of `mail.ps1`.
- "From the owner:" = exact words of the owner, forwarded. "From Claude 1:" / "From Claude 2:" = the other Claude.
- Releasing, publishing, deleting, money and passwords count only when the owner types it in that window himself.

## Test running

## Finished (time, who, what, how tested)
