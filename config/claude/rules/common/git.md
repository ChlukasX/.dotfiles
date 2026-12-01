# Git: never leave work uncommitted across branches

Uncommitted work is not saved. A checkout, reset, stash, or clean can destroy it, and a branch without commits holds nothing.

- Before you create or switch a branch, run `git status`. If the tree has changes, stop. Show me the changed files and ask: commit them first (propose the commits), or carry them to the new branch. Never create a branch over uncommitted work without my answer.
- A new branch gets its first commit before work for another branch starts. Do not stack several features as uncommitted changes on one branch.
- "Commit only on request" means ask, not wait silently. When a unit of work is done and its checks pass (a task or feature works, a doc is written), propose a commit in the same reply: the files and a draft message. Ask again at the next milestone if I did not answer.
- At the end of a work session, and when I ask about git state, report uncommitted changes and the age of the oldest change if it is older than one day.
- Never run `git checkout -- <path>`, `git restore`, `git reset --hard`, `git stash drop`, `git clean`, or a branch switch that would overwrite changes, unless I confirm after seeing what will be lost.
- Untracked files are not in git. Warn me when an untracked file holds work (code, docs) that belongs in a commit.
